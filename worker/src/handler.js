/**
 * Himla Väders server (Cloudflare Worker), på api.himlaweather.com.
 *
 * Två uppgifter:
 *  - Nycklarna ut ur appen (koden blir offentlig): Trafikverkets nyckel är
 *    en hemlighet här, och feedbacken går som mejl härifrån.
 *  - Cacha det som är samma för alla, där gränsen gäller hela appen och inte
 *    varje telefon: MET Norways nowcast (regnradarn) och ortnamn från
 *    Nominatim. Open-Meteo och SMHI hämtar telefonerna själva (gränsen där
 *    gäller per IP, så alla genom en server skulle slå i taket).
 *
 *   GET  /v1/nowcast?lat=&lon=   MET:s nowcast 2.0 complete, oförändrad JSON
 *   GET  /v1/roads?lat=&lon=     Trafikverkets väglag (30 km) och väderstationer
 *                                (25 km), oförändrad JSON
 *   GET  /v1/roads?lat=&lon=&fi=1  dessutom Fintraffics i Finland,
 *                                Vejdirektoratets stationer i Danmark och
 *                                Statens vegvesens i Norge, i samma form, med
 *                                källorna i RESPONSE.SOURCES (roads_fi.js,
 *                                roads_dk.js, roads_no.js)
 *   GET  /v1/place?lat=&lon=[&lang=] Nominatims reverse (zoom 14, svenska eller lang), oförändrad JSON
 *   GET  /v1/clouds?country=dk|fi|no  senaste molnmängden vid alla stationer
 *                                i landet (DMI, FMI, MET:s Frost), egen JSON
 *   GET  /v1/satellite?lat=&lon= satellitens värmebild (EUMETSAT) i en ruta på
 *                                0,1°, egen JSON (se satellite.js)
 *   GET  /v1/warnings?lat=&lon=[&lang=]  vädervarningarna som gäller punkten utanför
 *                                Sverige: MET Norway, FMI, DMI och resten av Europa
 *                                (MeteoAlarm, DWD), egen JSON (se warnings.js, europe.js)
 *   POST /v1/feedback            texten i kroppen, appens version i X-Version
 *
 * Positionerna avrundas till två decimaler (~1 km) här, som i appen, så att
 * alla i samma ruta delar svar. Cachen är Cloudflares (per datacenter); den
 * fungerar bara på en egen domän, inte på workers.dev.
 *
 * Hemligheter (wrangler secret put, lokalt i .dev.vars): TRAFIKVERKET_KEY,
 * FROST_CLIENT_ID och FEEDBACK_ADDRESS (feedbackens mottagare; står inte i
 * källkoden). Bindningen FEEDBACK_MAIL står i wrangler.toml.
 * (ntfy gick inte: ntfy.sh begränsar per IP även med gratiskonto, och
 * Workers delar IP med många andra, så det blev 429.)
 */

import {
  DIGITRAFFIC_HEADERS,
  FI_BOX,
  FORECASTS_URL,
  inBox,
  measurepoint,
  nearSections,
  nearStations,
  parseForecasts,
  parseSections,
  nearSweden,
  parseStations,
  SECTIONS_URL,
  STATIONS_URL,
  stationUrl,
} from "./roads_fi.js";
import {
  DK_BOX,
  measurepoint as dkMeasurepoint,
  stationBlock,
  tokenBody,
  VD_MEASUREMENTS_URL,
  VD_TOKEN_URL,
} from "./roads_dk.js";
import { VEJVEJR_STATIONS } from "../data/vejvejr-stations.js";
import {
  basicAuth,
  measurepoint as noMeasurepoint,
  NO_BOX,
  NPRA_MEASUREMENTS_URL,
  stationBlock as noStationBlock,
} from "./roads_no.js";
import { VEGVESEN_STATIONS } from "../data/vegvesen-stations.js";
import { grayToC, parseGray, SAT_DELAY_MS, SAT_NORTH, satCell, satCovers, satHour, satUrl } from "./satellite.js";
import {
  addDwdEnglish,
  DWD_EN_URL,
  DWD_SECONDS,
  dwdStamp,
  dwdUrl,
  europeAreaName,
  europeAt,
  europeFeed,
  europeLang,
  parseDwd,
  parseSwissCap,
  zipEntries,
} from "./europe.js";
import {
  dkAreasAt,
  DK_FRESH_MS,
  feedId,
  fetchFeed,
  FRESH_MS,
  hash,
  insideAny,
  KEEP_SECONDS,
  LANGS,
  localize,
  packList,
  sourceLang,
  unpackList,
  WARNING_COUNTRIES,
} from "./warnings.js";

/** MET och Nominatim vill kunna identifiera appen och nå utvecklaren. */
export const USER_AGENT = "HimlaVader/1.0 https://himlaweather.com hello@himlaweather.com";

const ROADS_SECONDS = 5 * 60;
const PLACE_SECONDS = 30 * 24 * 3600;
const CLOUDS_SECONDS = 10 * 60;
const FEEDBACK_MAX = 4000;

/**
 * `deps` byts ut i testerna: fetch (anropen utåt), cache (Cloudflares
 * caches.default) och EmailMessage (från cloudflare:email, se index.js).
 */
export async function handle(request, env, ctx, deps = {}) {
  const net = deps.fetch ?? fetch;
  const cache = deps.cache ?? caches.default;
  const url = new URL(request.url);
  try {
    if (request.method === "GET" && !(await withinLimit(request, env))) {
      return new Response("För många anrop på kort tid, vänta en stund", {
        status: 429,
        headers: { "Content-Type": "text/plain; charset=utf-8", "Retry-After": "60" },
      });
    }
    switch (`${request.method} ${url.pathname}`) {
      case "GET /v1/nowcast":
        return await nowcast(request, url, ctx, net, cache);
      case "GET /v1/roads":
        return await roads(url, env, ctx, net, cache);
      case "GET /v1/place":
        return await place(url, ctx, net, cache);
      case "GET /v1/clouds":
        return await clouds(url, env, ctx, net, cache);
      case "GET /v1/satellite":
        return await satellite(url, ctx, net, cache);
      case "GET /v1/warnings":
        return await warnings(url, ctx, net, cache);
      case "POST /v1/feedback":
        return await feedback(request, env, deps.EmailMessage);
      default:
        return text(404, "Finns inte");
    }
  } catch (e) {
    if (e instanceof BadRequest) return text(400, e.message);
    return text(502, "Källan svarade inte");
  }
}

class BadRequest extends Error {}

/**
 * Begränsningen per IP för alla GET-adresser (API_LIMIT, Cloudflares rate
 * limiting): generös nog att en telefon som bläddrar mellan många platser
 * aldrig når den, också när flera delar IP-adress hos operatören, men den
 * stoppar den som använder servern som sin egen. Appen tål 429 och visar då
 * det senast sparade. Feedbacken har sin egen, strängare (FEEDBACK_LIMIT).
 */
async function withinLimit(request, env) {
  if (!env.API_LIMIT) return true;
  const ip = request.headers.get("CF-Connecting-IP") ?? "okänd";
  const { success } = await env.API_LIMIT.limit({ key: ip });
  return success;
}

function text(status, body) {
  return new Response(body, {
    status,
    headers: { "Content-Type": "text/plain; charset=utf-8" },
  });
}

/** Två decimaler, som coarse() i appen. */
export function coarse(value) {
  return Math.round(value * 100) / 100;
}

/** lat och lon ur frågan, avrundade; fel om de saknas eller är orimliga. */
function position(url) {
  const lat = Number(url.searchParams.get("lat"));
  const lon = Number(url.searchParams.get("lon"));
  if (!url.searchParams.has("lat") || !url.searchParams.has("lon") ||
      !Number.isFinite(lat) || !Number.isFinite(lon) ||
      Math.abs(lat) > 90 || Math.abs(lon) > 180) {
    throw new BadRequest("lat och lon behövs");
  }
  return [coarse(lat), coarse(lon)];
}

/** Cachens nyckel: en egen URL per tjänst och ruta. */
function cacheKey(url, kind, lat, lon) {
  return new Request(`${url.origin}/cache/${kind}/${lat}/${lon}`);
}

/** Sparar svaret i cachen i `seconds` (efter att det skickats). */
function store(ctx, cache, key, response, seconds) {
  if (!(seconds > 0)) return; // också NaN (ingen Expires)
  const copy = new Response(response.clone().body, response);
  copy.headers.set("Cache-Control", `public, max-age=${seconds}`);
  ctx.waitUntil(cache.put(key, copy));
}

/**
 * MET:s nowcast: sparas så länge MET säger (Expires, oftast några minuter).
 * Appen skickar If-Modified-Since; har svaret inte ändrats blir det 304.
 */
async function nowcast(request, url, ctx, net, cache) {
  const [lat, lon] = position(url);
  const key = cacheKey(url, "nowcast", lat, lon);
  let response = await cache.match(key);
  if (!response) {
    const upstream = await net(
      `https://api.met.no/weatherapi/nowcast/2.0/complete?lat=${lat}&lon=${lon}`,
      { headers: { "User-Agent": USER_AGENT } },
    );
    if (upstream.status !== 200) return text(502, `MET svarade ${upstream.status}`);
    response = new Response(upstream.body, {
      headers: {
        "Content-Type": "application/json; charset=utf-8",
        ...pick(upstream.headers, ["Expires", "Last-Modified"]),
      },
    });
    const expires = Date.parse(upstream.headers.get("Expires") ?? "");
    store(ctx, cache, key, response, Math.floor((expires - Date.now()) / 1000));
  }
  const since = request.headers.get("If-Modified-Since");
  const modified = response.headers.get("Last-Modified");
  if (since && modified && Date.parse(since) >= Date.parse(modified)) {
    return new Response(null, { status: 304, headers: pick(response.headers, ["Expires", "Last-Modified"]) });
  }
  return response;
}

function pick(headers, names) {
  const out = {};
  for (const name of names) {
    const value = headers.get(name);
    if (value) out[name] = value;
  }
  return out;
}

/**
 * Bara fälten appen läser (roads.dart) och bara sträckor där väglaget inte
 * är normalt (ConditionCode 1, som appen hoppar över): 36 kB packat blev
 * 0,5 kB med samma innehåll för appen (2026-10-30).
 */
const ROAD_FIELDS = [
  "RoadNumber",
  "LocationText",
  "ConditionCode",
  "ConditionText",
  "Warning",
  "Cause",
  // När Trafikverket satte väglaget: rutan visar "sedan 06:26" (2026-11-03).
  "StartTime",
];
const STATION_FIELDS = [
  "Name",
  "Geometry.WGS84",
  "Observation.Air.Temperature.Value",
  "Observation.Air.Dewpoint.Value",
  "Observation.Surface.Temperature.Value",
  "Observation.Weather.Precipitation",
  "Observation.Aggregated30minutes.Precipitation.Rain",
  "Observation.Aggregated30minutes.Precipitation.Snow",
];

const include = (fields) => fields.map((f) => `<INCLUDE>${f}</INCLUDE>`).join("");

/**
 * Väglaget. Nyare appar frågar med fi=1: då Trafikverket bara i
 * Sverige och Fintraffic i Finland (båda nära gränsen), ihop i ett svar med
 * källorna i RESPONSE.SOURCES, så att appen anger rätt källa (Fintraffics
 * licens kräver det). Äldre appar får Trafikverkets svar som förut: de
 * skriver "Källa: Trafikverket" under allt.
 */
async function roads(url, env, ctx, net, cache) {
  const [lat, lon] = position(url);
  if (url.searchParams.get("fi") !== "1") return trafikverketOnly(url, env, ctx, net, cache, lat, lon);
  const key = cacheKey(url, "roads2", lat, lon);
  const hit = await cache.match(key);
  if (hit) return hit;
  const se = Boolean(env.TRAFIKVERKET_KEY) && nearSweden(lat, lon);
  const fi = inBox(FI_BOX, lat, lon);
  // Danmark bara när någon station ligger inom 25 km (inte i Göteborg).
  const dkNear = env.VD_PASSWORD && inBox(DK_BOX, lat, lon) ? nearStations(VEJVEJR_STATIONS, lat, lon) : [];
  const dk = dkNear.length > 0;
  // Norge likadant: bara när någon station ligger inom 25 km.
  const noNear =
    env.NPRA_USER && env.NPRA_PASSWORD && inBox(NO_BOX, lat, lon) ? nearStations(VEGVESEN_STATIONS, lat, lon) : [];
  const no = noNear.length > 0;
  const [tv, fin, den, nor] = await Promise.all([
    se ? trafikverket(env, net, lat, lon).catch(() => null) : [],
    fi ? finland(url, ctx, net, cache, lat, lon).catch(() => null) : null,
    dk ? denmark(url, env, ctx, net, cache, dkNear).catch(() => null) : null,
    no ? norway(url, env, ctx, net, cache, noNear).catch(() => null) : null,
  ]);
  // Ingen av källorna som frågades svarade: appen visar då ingen ruta
  // (hellre än ett tomt svar som ser ut som normalt väglag).
  const asked = [se && tv, fi && fin, dk && den, no && nor].filter((x) => x !== false);
  if (asked.length && asked.every((x) => x === null)) return text(502, "Källan svarade inte");
  const result = [...(tv ?? [])];
  const sources = [];
  if (result.some((r) => r.RoadCondition?.length || r.WeatherMeasurepoint?.length)) sources.push("Trafikverket");
  if (fin) {
    result.push({ RoadCondition: fin.sections }, { WeatherMeasurepoint: fin.stations });
    if (fin.sections.length || fin.stations.length) sources.push("Fintraffic");
  }
  if (den) {
    result.push({ WeatherMeasurepoint: den });
    if (den.length) sources.push("Vejdirektoratet");
  }
  if (nor) {
    result.push({ WeatherMeasurepoint: nor });
    if (nor.length) sources.push("Vegvesen");
  }
  const response = new Response(JSON.stringify({ RESPONSE: { RESULT: result, SOURCES: sources } }), {
    headers: { "Content-Type": "application/json; charset=utf-8" },
  });
  store(ctx, cache, key, response, ROADS_SECONDS);
  return response;
}

/** Trafikverkets fråga: väglaget inom 30 km och stationerna inom 25 km. */
function trafikverketXml(env, lat, lon) {
  const at = `${lon} ${lat}`;
  return (
    `<REQUEST><LOGIN authenticationkey="${env.TRAFIKVERKET_KEY}"/>` +
    '<QUERY objecttype="RoadCondition" schemaversion="1.2">' +
    `<FILTER><AND><WITHIN name="Geometry.WGS84" shape="center" value="${at}" radius="30000m"/>` +
    '<GT name="ConditionCode" value="1"/></AND></FILTER>' +
    include(ROAD_FIELDS) +
    "</QUERY>" +
    '<QUERY objecttype="WeatherMeasurepoint" schemaversion="2.1">' +
    `<FILTER><WITHIN name="Geometry.WGS84" shape="center" value="${at}" radius="25000m"/></FILTER>` +
    include(STATION_FIELDS) +
    "</QUERY></REQUEST>"
  );
}

function trafikverketFetch(env, net, lat, lon) {
  return net("https://api.trafikinfo.trafikverket.se/v2/data.json", {
    method: "POST",
    headers: { "Content-Type": "text/xml" },
    body: trafikverketXml(env, lat, lon),
  });
}

/** Trafikverkets RESULT-lista, eller null om Trafikverket inte svarade. */
async function trafikverket(env, net, lat, lon) {
  const upstream = await trafikverketFetch(env, net, lat, lon);
  if (upstream.status !== 200) return null;
  return (await upstream.json())?.RESPONSE?.RESULT ?? [];
}

/** Äldre appar: Trafikverkets svar oförändrat, som före Finland. */
async function trafikverketOnly(url, env, ctx, net, cache, lat, lon) {
  if (!env.TRAFIKVERKET_KEY) return text(503, "Ingen nyckel");
  const key = cacheKey(url, "roads", lat, lon);
  const hit = await cache.match(key);
  if (hit) return hit;
  const upstream = await trafikverketFetch(env, net, lat, lon);
  if (upstream.status !== 200) return text(502, `Trafikverket svarade ${upstream.status}`);
  const response = new Response(upstream.body, {
    headers: { "Content-Type": "application/json; charset=utf-8" },
  });
  store(ctx, cache, key, response, ROADS_SECONDS);
  return response;
}

/**
 * Finland: sträckorna med väglaget och de närmaste stationerna, i
 * Trafikverkets form (roads_fi.js). null om Fintraffic inte svarade alls.
 */
async function finland(url, ctx, net, cache, lat, lon) {
  const [sections, conditions, stations] = await Promise.all([
    digitraffic(url, ctx, net, cache, "sections", SECTIONS_URL, DAY_MS, parseSections),
    digitraffic(url, ctx, net, cache, "forecasts", FORECASTS_URL, FI_FORECAST_MS, parseForecasts),
    digitraffic(url, ctx, net, cache, "stations", STATIONS_URL, DAY_MS, parseStations),
  ]);
  if (sections === null && stations === null) return null;
  const closest = nearStations(stations ?? [], lat, lon);
  const points = await Promise.all(closest.map((s) => fiStation(url, ctx, net, cache, s)));
  return {
    // Utan prognoserna går väglaget inte att säga: inga sträckor hellre än gamla.
    sections: nearSections(sections ?? [], conditions ?? {}, lat, lon),
    stations: points.filter(Boolean),
  };
}

const DAY_MS = 24 * 3600_000;

/** Prognoserna kollas så ofta (If-None-Match: oftast 304, inget att läsa). */
const FI_FORECAST_MS = 10 * 60_000;

/** Digitraffics listor, tolkade, i minnet och i cachen (som varningarna). */
const fiMemo = new Map();

/** Testerna: glöm listorna i minnet, så att varje test börjar från cachen. */
export function forgetFinland() {
  fiMemo.clear();
}

async function digitraffic(url, ctx, net, cache, name, source, freshMs, parse) {
  const dataKey = new Request(`${url.origin}/cache/fi/${name}`);
  const metaKey = new Request(`${url.origin}/cache/fi/${name}-meta`);
  let memo = fiMemo.get(name);
  if (!memo) {
    const [meta, data] = await Promise.all([cache.match(metaKey), cache.match(dataKey)]);
    if (meta && data) memo = { ...(await meta.json()), data: await data.json() };
  }
  const now = Date.now();
  if (memo && now - memo.checked < freshMs) {
    fiMemo.set(name, memo);
    return memo.data;
  }
  let r;
  try {
    const headers = { ...DIGITRAFFIC_HEADERS, "User-Agent": USER_AGENT };
    if (memo?.etag) headers["If-None-Match"] = memo.etag;
    r = await net(source, { headers });
  } catch {
    return memo?.data ?? null;
  }
  if (r.status === 304 && memo) {
    memo = { ...memo, checked: now };
  } else if (r.status === 200) {
    memo = { etag: r.headers.get("ETag"), checked: now, data: parse(await r.json()) };
    store(ctx, cache, dataKey, new Response(JSON.stringify(memo.data)), KEEP_SECONDS);
  } else {
    return memo?.data ?? null;
  }
  const { data, ...meta } = memo;
  store(ctx, cache, metaKey, new Response(JSON.stringify(meta)), KEEP_SECONDS);
  fiMemo.set(name, memo);
  return data;
}

/**
 * Danmark: de närmaste stationernas mätningar som WeatherMeasurepoint
 * (roads_dk.js), varje station delad ROADS_SECONDS. Saknas någon i cachen
 * behövs mätningarnas XML (vdMeasurements). null om Vejdirektoratet inte
 * svarade och inget fanns sparat.
 */
async function denmark(url, env, ctx, net, cache, near) {
  const keys = near.map((s) => new Request(`${url.origin}/cache/dk/station/${s[0]}`));
  const hits = await Promise.all(keys.map((k) => cache.match(k)));
  const points = await Promise.all(hits.map((h) => (h ? h.json() : undefined)));
  if (points.some((p) => p === undefined)) {
    const xml = await vdMeasurements(url, env, ctx, net, cache);
    if (xml === null && points.every((p) => p === undefined)) return null;
    const now = Date.now();
    for (let i = 0; i < near.length; i++) {
      if (points[i] !== undefined || xml === null) continue;
      points[i] = dkMeasurepoint(near[i], stationBlock(xml, near[i][0]), now);
      // Också "ingen mätning" sparas, så att filen inte hämtas igen för den.
      store(ctx, cache, keys[i], new Response(JSON.stringify(points[i])), ROADS_SECONDS);
    }
  }
  return points.filter(Boolean);
}

/** Mätningarnas XML så här ofta högst (Vejdirektoratet ber om lokala kopior). */
const VD_FRESH_MS = 5 * 60_000;

/** Mätningarna och token i minnet (isolatet); XML:en också i cachen. */
let vdMemo = null;
let vdToken = null;

/** Testerna: glöm Danmark i minnet. */
export function forgetDenmark() {
  vdMemo = null;
  vdToken = null;
}

async function vdMeasurements(url, env, ctx, net, cache) {
  const now = Date.now();
  if (vdMemo && now - vdMemo.at < VD_FRESH_MS) return vdMemo.text;
  const key = new Request(`${url.origin}/cache/dk/measurements`);
  const hit = await cache.match(key);
  const at = Number(hit?.headers.get("X-Fetched"));
  if (hit && now - at < VD_FRESH_MS) {
    vdMemo = { text: await hit.text(), at };
    return vdMemo.text;
  }
  try {
    const token = await vdBearer(env, net, now);
    const r = await net(VD_MEASUREMENTS_URL, { headers: { Authorization: `Bearer ${token}`, "User-Agent": USER_AGENT } });
    if (r.status === 401) vdToken = null;
    if (r.status !== 200) throw new Error(`Vejdirektoratet ${r.status}`);
    vdMemo = { text: await r.text(), at: now };
  } catch {
    // Hellre en äldre fil (mätningarna själva gallras efter två timmar) än ingen.
    return vdMemo?.text ?? (hit ? hit.text() : null);
  }
  store(ctx, cache, key, new Response(vdMemo.text, { headers: { "X-Fetched": String(now) } }), KEEP_SECONDS);
  return vdMemo.text;
}

/**
 * Norge: de närmaste stationernas mätningar som WeatherMeasurepoint
 * (roads_no.js), som Danmark: varje station delad ROADS_SECONDS, och
 * saknas någon i cachen behövs mätningarnas XML (npraMeasurements). null
 * om Statens vegvesen inte svarade och inget fanns sparat.
 */
async function norway(url, env, ctx, net, cache, near) {
  const keys = near.map((s) => new Request(`${url.origin}/cache/no/station/${s[0]}`));
  const hits = await Promise.all(keys.map((k) => cache.match(k)));
  const points = await Promise.all(hits.map((h) => (h ? h.json() : undefined)));
  if (points.some((p) => p === undefined)) {
    const xml = await npraMeasurements(url, env, ctx, net, cache);
    if (xml === null && points.every((p) => p === undefined)) return null;
    const now = Date.now();
    for (let i = 0; i < near.length; i++) {
      if (points[i] !== undefined || xml === null) continue;
      points[i] = noMeasurepoint(near[i], noStationBlock(xml, near[i][0]), now);
      // Också "ingen mätning" sparas, så att filen inte letas igenom igen för den.
      store(ctx, cache, keys[i], new Response(JSON.stringify(points[i])), ROADS_SECONDS);
    }
  }
  return points.filter(Boolean);
}

/** Mätningarna i minnet (isolatet); XML:en också i cachen. */
let npraMemo = null;

/** Testerna: glöm Norge i minnet. */
export function forgetNorway() {
  npraMemo = null;
}

/**
 * Mätningarnas XML, hämtad högst var femte minut (VD_FRESH_MS, samma
 * takt som Danmark; stationerna mäter var tionde minut). Filen har
 * Last-Modified: med If-Modified-Since svarar servern 304 när inget nytt
 * kommit, och då behöver de 2,2 MB inte hämtas igen.
 */
async function npraMeasurements(url, env, ctx, net, cache) {
  const now = Date.now();
  if (npraMemo && now - npraMemo.at < VD_FRESH_MS) return npraMemo.text;
  const key = new Request(`${url.origin}/cache/no/measurements`);
  const hit = npraMemo ? null : await cache.match(key);
  if (hit) {
    npraMemo = { text: await hit.text(), at: Number(hit.headers.get("X-Fetched")), modified: hit.headers.get("X-Modified") };
    if (now - npraMemo.at < VD_FRESH_MS) return npraMemo.text;
  }
  try {
    const headers = { Authorization: basicAuth(env.NPRA_USER, env.NPRA_PASSWORD), "User-Agent": USER_AGENT };
    if (npraMemo?.modified) headers["If-Modified-Since"] = npraMemo.modified;
    const r = await net(NPRA_MEASUREMENTS_URL, { headers });
    if (r.status === 304 && npraMemo) {
      npraMemo = { ...npraMemo, at: now };
    } else if (r.status === 200) {
      npraMemo = { text: await r.text(), at: now, modified: r.headers.get("Last-Modified") };
    } else {
      throw new Error(`Statens vegvesen ${r.status}`);
    }
  } catch {
    // Hellre en äldre fil (mätningarna själva gallras efter två timmar) än ingen.
    return npraMemo?.text ?? null;
  }
  const meta = { "X-Fetched": String(now), ...(npraMemo.modified ? { "X-Modified": npraMemo.modified } : {}) };
  store(ctx, cache, key, new Response(npraMemo.text, { headers: meta }), KEEP_SECONDS);
  return npraMemo.text;
}

/** En token för servicekontot (giltig en timme), ny efter 50 minuter. */
async function vdBearer(env, net, now) {
  if (vdToken && now < vdToken.until) return vdToken.token;
  const r = await net(VD_TOKEN_URL, {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: tokenBody(env.VD_PASSWORD),
  });
  if (r.status !== 200) throw new Error(`token ${r.status}`);
  const json = await r.json();
  vdToken = { token: json.access_token, until: now + Math.min(50 * 60, (json.expires_in ?? 3600) - 300) * 1000 };
  return vdToken.token;
}

/** En stations mätningar som WeatherMeasurepoint, delade ROADS_SECONDS; null om det inte gick. */
async function fiStation(url, ctx, net, cache, station) {
  const key = new Request(`${url.origin}/cache/fi/station/${station[0]}`);
  const hit = await cache.match(key);
  if (hit) return hit.json();
  try {
    const r = await net(stationUrl(station[0]), { headers: { ...DIGITRAFFIC_HEADERS, "User-Agent": USER_AGENT } });
    if (r.status !== 200) return null;
    const point = measurepoint(station, await r.json(), Date.now());
    store(ctx, cache, key, new Response(JSON.stringify(point)), ROADS_SECONDS);
    return point;
  } catch {
    return null;
  }
}

/**
 * Ortnamn från Nominatim (när telefonen saknar egen tjänst). Nominatim
 * tillåter högst ett anrop i sekunden för hela appen, så svaret sparas
 * länge: orter flyttar inte. Zoom 14 (by) och inte 10 (stad): på zoom 10
 * blev Ärla "Eskilstuna kommun" (2026-11-03); appen tar city, town,
 * village, municipality i den ordningen, så städerna heter som förut.
 */
async function place(url, ctx, net, cache) {
  const [lat, lon] = position(url);
  // Appens språk (äldre appar skickar inget: svenska).
  const lang = LANGS.includes(url.searchParams.get("lang"))
    ? url.searchParams.get("lang")
    : "sv";
  const key = cacheKey(url, lang === "sv" ? "place14" : `place14-${lang}`, lat, lon);
  const hit = await cache.match(key);
  if (hit) return hit;
  const upstream = await net(
    `https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${lat}&lon=${lon}&zoom=14&accept-language=${lang}`,
    { headers: { "User-Agent": USER_AGENT } },
  );
  if (upstream.status !== 200) return text(502, `Nominatim svarade ${upstream.status}`);
  const response = new Response(upstream.body, {
    headers: { "Content-Type": "application/json; charset=utf-8" },
  });
  store(ctx, cache, key, response, PLACE_SECONDS);
  return response;
}

/**
 * Molnen just nu utanför Sverige (appen rättar timmen nu med närmaste
 * station, se observed.dart; SMHI hämtar telefonen själv). Hela landet i
 * ett svar utan position, så alla delar samma svar och ingen position
 * lämnar telefonen. Svaret: {"stations": [{"id", "lat", "lon", "time"
 * (UTC, ISO), "cloud" (%)}]}, senaste mätningen per station.
 */
async function clouds(url, env, ctx, net, cache) {
  const country = url.searchParams.get("country");
  const source = CLOUD_SOURCES[country];
  if (!source) throw new BadRequest("country ska vara dk, fi eller no");
  if (country === "no" && !env.FROST_CLIENT_ID) return text(503, "Ingen nyckel");
  const key = new Request(`${url.origin}/cache/clouds/${country}`);
  const hit = await cache.match(key);
  if (hit) return hit;
  const stations = await source(net, env, new Date());
  if (stations === null) return text(502, "Källan svarade inte");
  const response = new Response(JSON.stringify({ stations }), {
    headers: { "Content-Type": "application/json; charset=utf-8" },
  });
  store(ctx, cache, key, response, CLOUDS_SECONDS);
  return response;
}

/**
 * Satellitens värmebild i rutan (0,1°) och 0,13° norr om den, från senaste
 * timbilden (finns den inte än: timmen före). Svaret:
 * {"time" (UTC, ISO), "temp", "tempNorth" (°C, null om punkten saknas)},
 * sparat tills nästa timbild bör finnas. 502 om ingen bild svarar (appen
 * räknar då molnen som förut). Utanför satellitens bild (satCovers) direkt
 * {"time": null, ...} utan fråga till EUMETSAT.
 */
async function satellite(url, ctx, net, cache) {
  const [lat0, lon0] = position(url);
  const lat = satCell(lat0);
  const lon = satCell(lon0);
  // Utanför satellitens bild: svara direkt utan att fråga EUMETSAT. Äldre
  // appar frågar överallt; time null läser de som "ingen bild".
  if (!satCovers(lat, lon)) {
    return new Response(JSON.stringify({ time: null, temp: null, tempNorth: null }), {
      headers: { "Content-Type": "application/json; charset=utf-8" },
    });
  }
  const key = new Request(`${url.origin}/cache/satellite/${lat}/${lon}`);
  const hit = await cache.match(key);
  if (hit) return hit;
  const now = Date.now();
  const gray = async (la, time) => {
    const r = await net(satUrl(la, lon, time), { headers: { "User-Agent": USER_AGENT } });
    return r.status === 200 ? parseGray(await r.text()) : null;
  };
  for (const t of [satHour(now), satHour(now) - 3600 * 1000]) {
    const time = new Date(t).toISOString().slice(0, 19) + "Z";
    const [a, b] = await Promise.all([gray(lat, time), gray(lat + SAT_NORTH, time)]);
    if (a === null && b === null) continue;
    const response = new Response(
      JSON.stringify({
        time,
        temp: a === null ? null : grayToC(a),
        tempNorth: b === null ? null : grayToC(b),
      }),
      { headers: { "Content-Type": "application/json; charset=utf-8" } },
    );
    // Till nästa timbild; är det timmen före (den nya är sen) bara fem
    // minuter, så att den nya kommer med när den finns.
    const seconds = t === satHour(now)
      ? Math.max(60, Math.round((t + 3600 * 1000 + SAT_DELAY_MS - now) / 1000))
      : 300;
    store(ctx, cache, key, response, seconds);
    return response;
  }
  return text(502, "Källan svarade inte");
}

/**
 * Vädervarningarna som gäller punkten, på appens språk:
 * {"warnings": [{"id", "source", "level" (yellow|orange|red), "event",
 * "area", "start", "end" (ISO eller null), "sections": [{"code", "title",
 * "text"}]}]}. Norge, Finland och Danmark när punkten ligger i landets
 * ruta, övriga Europa (europeAt) där punkten ligger; i Sverige och utanför
 * Europa blir listan tom. Svarar inte en källa blir det 502 (appen behåller
 * det förra).
 */
async function warnings(url, ctx, net, cache) {
  const [lat, lon] = position(url);
  const lang = LANGS.includes(url.searchParams.get("lang")) ? url.searchParams.get("lang") : "sv";
  const found = [];
  for (const [country, [s, n, w, e]] of Object.entries(WARNING_COUNTRIES)) {
    if (lat < s || lat > n || lon < w || lon > e) continue;
    const src = sourceLang(country, lang);
    const all = await countryWarnings(url, ctx, net, cache, country, src);
    if (all === null) return text(502, "Källan svarade inte");
    const codesAt = country === "dk" ? dkAreasAt(lat, lon) : null;
    found.push(...localize(all, lat, lon, Date.now(), lang, src, codesAt));
  }
  for (const [country, codesAt] of europeAt(lat, lon)) {
    const src = europeLang(country);
    let all = country === "de"
      ? await dwdWarnings(url, ctx, net, cache, lat, lon)
      : await countryWarnings(url, ctx, net, cache, country, src, europeFeed(country, Date.now()));
    if (all === null) return text(502, "Källan svarade inte");
    if (country === "ch") all = await swissTexts(url, ctx, net, cache, all, lat, lon);
    found.push(...localize(all, lat, lon, Date.now(), lang, src, codesAt, europeAreaName(country)));
  }
  return new Response(JSON.stringify({ warnings: found }), {
    headers: { "Content-Type": "application/json; charset=utf-8" },
  });
}

/**
 * Tysklands varningar för rutan (DWD per punkt), sparade DWD_SECONDS, med
 * den engelska texten när punkten har varningar. null om DWD inte svarar.
 */
async function dwdWarnings(url, ctx, net, cache, lat, lon) {
  const key = cacheKey(url, "dwd", lat, lon);
  const hit = await cache.match(key);
  if (hit) return hit.json();
  const r = await net(dwdUrl(lat, lon), { headers: { "User-Agent": USER_AGENT } });
  if (r.status !== 200) return null;
  let list = parseDwd(await r.json(), Date.now());
  if (list.length) list = addDwdEnglish(list, await dwdEnglish(net, list));
  store(ctx, cache, key, new Response(JSON.stringify(list)), DWD_SECONDS);
  return list;
}

/**
 * DWD:s engelska CAP-filer för varningarna i [list]: arkivet i minnet
 * DWD_SECONDS, därefter frågas DWD om det ändrats (If-Modified-Since).
 * Bara filerna med varningarnas tidsstämpel packas upp, en gång. Går det
 * inte: de förra, eller inga (varningarna står då på tyska).
 */
let dwdEn = null;

async function dwdEnglish(net, list) {
  const now = Date.now();
  if (!dwdEn || now - dwdEn.at >= DWD_SECONDS * 1000) {
    try {
      const headers = { "User-Agent": USER_AGENT };
      if (dwdEn?.modified) headers["If-Modified-Since"] = dwdEn.modified;
      const r = await net(DWD_EN_URL, { headers });
      if (r.status === 200) {
        dwdEn = { at: now, modified: r.headers.get("Last-Modified"), entries: zipEntries(await r.arrayBuffer()) };
      } else if (dwdEn) {
        dwdEn.at = now; // 304, eller fel: de förra i fem minuter till
      }
    } catch {
      // DWD svarade inte: tyskan räcker
    }
  }
  const stamps = new Set(list.map((w) => w.stamp).filter(Boolean));
  const out = [];
  for (const e of dwdEn?.entries ?? []) {
    if (!stamps.has(dwdStamp(e.name))) continue;
    try {
      e.text ??= await e.read();
      out.push(e.text);
    } catch {
      // trasig fil: den varningen står på tyska
    }
  }
  return out;
}

/**
 * Schweiz: texten (rubriken och avsnitten) till varningarna som gäller
 * punkten, ur varningens CAP. Sparas per CAP-adress (en ny version av
 * varningen får en ny); går det inte visas varningen utan text.
 */
const swissCaps = new Map();

async function swissTexts(url, ctx, net, cache, all, lat, lon) {
  return Promise.all(
    all.map(async (w) => {
      if (!w.cap) return w;
      const [s, n, west, east] = w.bbox;
      if (lat < s || lat > n || lon < west || lon > east || !insideAny(w.polygons, lat, lon)) return w;
      let texts = swissCaps.get(w.cap);
      if (!texts) {
        const key = new Request(`${url.origin}/cache/warnings/ch-cap/${hash(w.cap)}`);
        const hit = await cache.match(key);
        if (hit) {
          texts = await hit.json();
        } else {
          const r = await net(w.cap, { headers: { "User-Agent": USER_AGENT } }).catch(() => null);
          if (r?.status !== 200) return w;
          texts = parseSwissCap(await r.text());
          if (!texts) return w;
          store(ctx, cache, key, new Response(JSON.stringify(texts)), KEEP_SECONDS);
        }
        swissCaps.set(w.cap, texts);
      }
      return { ...w, ...texts };
    }),
  );
}

/**
 * Tolkade varningar per flöde (feedId): i minnet, annars i cachen; äldre än
 * 15 minuter (Danmark: 4, MeteoAlarms krav) frågas källan om något ändrats (ETag/Last-Modified), och bara
 * ett nytt svar tolkas. Listan och uppgifterna om den (etag, modified,
 * checked) sparas var för sig, så att en 304 bara skriver om den lilla.
 * Svarar inte källan används den sparade listan (utgångna varningar
 * sorteras bort i localize); finns ingen blir det null.
 */
const parsed = new Map();

/** Tömmer minnet (testerna). */
export const forgetWarnings = () => {
  parsed.clear();
  swissCaps.clear();
  dwdEn = null;
};

/** [feed]: övriga Europas flöde (europeFeed); de frågas var 4:e minut som Danmark. */
async function countryWarnings(url, ctx, net, cache, country, src, feed = null) {
  const id = feed ? country : feedId(country, src);
  // list2: ringarna en gång (packList); den gamla /list läses inte längre.
  const listKey = new Request(`${url.origin}/cache/warnings/${id}/list2`);
  const metaKey = new Request(`${url.origin}/cache/warnings/${id}/meta`);
  let memo = parsed.get(id);
  if (!memo) {
    const [meta, list] = await Promise.all([cache.match(metaKey), cache.match(listKey)]);
    if (meta && list) memo = { ...(await meta.json()), list: unpackList(await list.json()) };
  }
  const now = Date.now();
  if (memo && now - memo.checked < (country === "dk" || feed ? DK_FRESH_MS : FRESH_MS)) {
    parsed.set(id, memo);
    return memo.list;
  }
  const fresh = await fetchFeed(id, net, USER_AGENT, memo, feed);
  if (fresh === null) return memo?.list ?? null;
  if (fresh.same) {
    memo = { ...memo, checked: now };
  } else {
    memo = { etag: fresh.etag, modified: fresh.modified, digest: fresh.digest, checked: now, list: fresh.list };
    store(ctx, cache, listKey, new Response(JSON.stringify(packList(memo.list))), KEEP_SECONDS);
  }
  const { list, ...meta } = memo;
  store(ctx, cache, metaKey, new Response(JSON.stringify(meta)), KEEP_SECONDS);
  parsed.set(id, memo);
  return list;
}

/** Åttondelar till procent; 9 (himlen skymd, dimma) räknas som mulet. */
export const octas = (v) => (v >= 9 ? 100 : Math.max(0, v) * 12.5);

/** Senaste per station ur [{id, lat, lon, time, cloud}]. */
function latest(rows) {
  const out = new Map();
  for (const r of rows) {
    if (!Number.isFinite(r.cloud) || !Number.isFinite(r.lat) || !Number.isFinite(r.lon)) continue;
    const old = out.get(r.id);
    if (!old || Date.parse(r.time) > Date.parse(old.time)) out.set(r.id, r);
  }
  return [...out.values()];
}

/**
 * MET:s stationer som mäter molnen varje timme eller oftare (Frost,
 * availableTimeSeries 2026-11-08); övriga mäter var 3:e–6:e timme eller
 * ligger till havs. Platserna står här så att ett anrop räcker.
 */
export const FROST_STATIONS = {
  SN18700: [59.9423, 10.72], // Oslo - Blindern
  SN17150: [59.3742, 10.798], // Rygge
  SN50500: [60.2892, 5.2265], // Flesland
  SN44560: [58.8843, 5.6370], // Sola
  SN69100: [63.4597, 10.9305], // Værnes
  SN87110: [69.3073, 16.1312], // Andøya
  SN90490: [69.6767, 18.9133], // Tromsø - Langnes
};

const CLOUD_SOURCES = {
  /** DMI metObs (ingen nyckel): cloud_cover i %, var 10:e minut. */
  async dk(net) {
    const r = await net(
      "https://opendataapi.dmi.dk/v2/metObs/collections/observation/items" +
        "?parameterId=cloud_cover&period=latest-hour&limit=10000",
    );
    if (r.status !== 200) return null;
    const json = await r.json();
    return latest(
      (json.features ?? []).map((f) => ({
        id: `dk-${f.properties?.stationId}`,
        lat: f.geometry?.coordinates?.[1],
        lon: f.geometry?.coordinates?.[0],
        time: f.properties?.observed,
        cloud: Math.min(100, Number(f.properties?.value)),
      })),
    );
  },

  /** FMI (ingen nyckel): n_man i åttondelar, varje timme, senaste tre timmarna. */
  async fi(net, env, now) {
    const start = new Date(now.getTime() - 3 * 3600 * 1000);
    start.setUTCMinutes(0, 0, 0);
    const r = await net(
      "https://opendata.fmi.fi/wfs?service=WFS&version=2.0.0&request=getFeature" +
        "&storedquery_id=fmi::observations::weather::simple&bbox=19,59.5,32,70.2" +
        `&parameters=n_man&timestep=60&starttime=${start.toISOString().slice(0, 19)}Z`,
    );
    if (r.status !== 200) return null;
    return latest(parseFmi(await r.text()));
  },

  /** MET Norway Frost (FROST_CLIENT_ID som användarnamn): åttondelar. */
  async no(net, env) {
    const r = await net(
      "https://frost.met.no/observations/v0.jsonld?elements=cloud_area_fraction" +
        `&referencetime=latest&maxage=PT3H&sources=${Object.keys(FROST_STATIONS).join(",")}`,
      { headers: { Authorization: `Basic ${btoa(`${env.FROST_CLIENT_ID}:`)}`, "User-Agent": USER_AGENT } },
    );
    if (r.status === 404) return []; // inga mätningar senaste tre timmarna
    if (r.status !== 200) return null;
    const json = await r.json();
    return latest(
      (json.data ?? []).map((d) => {
        const id = String(d.sourceId).split(":")[0];
        const [lat, lon] = FROST_STATIONS[id] ?? [];
        return { id: `no-${id}`, lat, lon, time: d.referenceTime, cloud: octas(Number(d.observations?.[0]?.value)) };
      }),
    );
  },
};

/** FMI:s "simple"-svar: ett element per station och timme. */
export function parseFmi(xml) {
  const rows = [];
  for (const part of xml.split("<BsWfs:BsWfsElement").slice(1)) {
    const pos = /<gml:pos>\s*([\d.]+)\s+([\d.]+)/.exec(part);
    const time = /<BsWfs:Time>([^<]+)</.exec(part)?.[1];
    const value = /<BsWfs:ParameterValue>([^<]+)</.exec(part)?.[1];
    if (!pos || !time || !value || value === "NaN") continue;
    rows.push({ id: `fi-${pos[1]},${pos[2]}`, lat: Number(pos[1]), lon: Number(pos[2]), time, cloud: octas(Number(value)) });
  }
  return rows;
}

/**
 * Feedback som mejl till utvecklaren (Cloudflare Email Routing,
 * FEEDBACK_MAIL; den kan bara skicka till den bekräftade adressen). Skydd
 * mot skräp: texten får inte vara tom eller för lång, och samma IP får
 * skicka ett fåtal i minuten (FEEDBACK_LIMIT, Cloudflares rate limiting).
 */
async function feedback(request, env, EmailMessage) {
  if (!env.FEEDBACK_MAIL || !env.FEEDBACK_ADDRESS || !EmailMessage) return text(503, "Ingen mottagare");
  if (env.FEEDBACK_LIMIT) {
    const ip = request.headers.get("CF-Connecting-IP") ?? "okänd";
    const { success } = await env.FEEDBACK_LIMIT.limit({ key: ip });
    if (!success) return text(429, "För många på kort tid, vänta en stund");
  }
  const body = (await request.text()).trim();
  if (!body) throw new BadRequest("Tom text");
  if (body.length > FEEDBACK_MAX) throw new BadRequest("För lång text");
  const version = (request.headers.get("X-Version") ?? "").replace(/[^\w.+-]/g, "").slice(0, 32);
  const raw = feedbackMail(FEEDBACK_FROM, env.FEEDBACK_ADDRESS, `Himla Väder feedback ${version}`.trim(), body);
  try {
    await env.FEEDBACK_MAIL.send(new EmailMessage(FEEDBACK_FROM, env.FEEDBACK_ADDRESS, raw));
  } catch {
    return text(502, "Mejlet gick inte iväg");
  }
  return text(200, "Tack!");
}

/** Avsändaren: en adress på domänen (Email Routing kräver det). */
const FEEDBACK_FROM = "feedback@himlaweather.com";

/** Ett enkelt textmejl (MIME) med svenska tecken i ämne och text. */
export function feedbackMail(from, to, subject, body) {
  const b64 = (s) => {
    let bin = "";
    for (const byte of new TextEncoder().encode(s)) bin += String.fromCharCode(byte);
    return btoa(bin);
  };
  return [
    `From: =?UTF-8?B?${b64("Himla Väder")}?= <${from}>`,
    `To: ${to}`,
    `Subject: =?UTF-8?B?${b64(subject)}?=`,
    `Date: ${new Date().toUTCString()}`,
    `Message-ID: <${crypto.randomUUID()}@himlaweather.com>`,
    "MIME-Version: 1.0",
    "Content-Type: text/plain; charset=UTF-8",
    "Content-Transfer-Encoding: base64",
    "",
    b64(body).replace(/.{76}/g, "$&\r\n"),
    "",
  ].join("\r\n");
}
