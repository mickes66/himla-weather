/**
 * Vädervarningarna i resten av Europa (Norden: warnings.js; Sverige frågar
 * appen SMHI om själv). Från MeteoAlarm (feeds-<land>, samma villkor och
 * samma tolkning som Danmark, se warnings.js), utom:
 *  - Tyskland: MeteoAlarms flöde är 10 MB. DWD:s WFS svarar i stället per
 *    punkt (kommunerna), ~1 kB; källan DWD anges (GeoNutzV), inget
 *    realtidskrav. Sparas per ruta (~1 km) i DWD_SECONDS. WFS:en har bara
 *    tyska, så texten tas på engelska ur DWD:s CAP-arkiv (DWD_EN_URL, alla
 *    Tysklands varningar, ~300 kB zip) när punkten har en varning; som
 *    övriga Europa. Saknas den står den tyska kvar.
 *  - Schweiz: MeteoAlarms JSON är 23 MB (alla ytor på fem språk).
 *    Atom-flödet (~1–2 MB) har en yta per varning men ingen text; texten
 *    hämtas bara för varningarna som gäller punkten, ur varningens CAP
 *    (~50 kB XML), och sparas så länge varningen finns.
 *  - Tjeckien: flödet har bara ORP-nummer (CISORP), och några ytor för dem
 *    har vi inte hittat. Kommer senare, utan ny app.
 *
 * Vilket land: områdena (data/europe-areas.js) är också landets gräns. De
 * länder vars flöden har egna ytor (Storbritannien, Ukraina, Estland …) och
 * Tyskland och Schweiz har bara gränsen. Ligger punkten i inget område tas
 * det närmaste inom NEAR_KM: ytorna är förenklade (~500 m), så en strand
 * eller en gränsort kan hamna strax utanför.
 *
 * MeteoAlarm frågas var 4:e minut (kravet), men bara för länder där någon
 * frågar. Flödena har varken ETag eller Last-Modified: fetchFeed jämför en
 * SHA-1 av svaret, och bara ett ändrat flöde tolkas.
 */

import { AREAS, OUTLINES } from "../data/europe-areas.js";
import {
  boxOf,
  clean,
  decode,
  fmiRing,
  hash,
  LEVELS,
  METEOALARM_TYPES,
  param,
  parseMeteoAlarm,
  sections,
  tag,
  thin,
} from "./warnings.js";

/** Avståndet (km) till närmaste område när punkten inte ligger i något. */
export const NEAR_KM = 2;

/** Tyskland: hur länge DWD:s svar för en ruta sparas. */
export const DWD_SECONDS = 5 * 60;

/**
 * Länderna: flödets namn hos MeteoAlarm, tidszonen (när varningen
 * utfärdades) och vädertjänstens namn (villkorens krav; flödenas
 * senderName är ibland en meteorologs namn). Utan service: senderName
 * (Bosnien och Ukraina har två tjänster).
 */
export const COUNTRIES = {
  at: { slug: "austria", tz: "Europe/Vienna", service: "GeoSphere Austria" },
  ba: { slug: "bosnia-herzegovina", tz: "Europe/Sarajevo" },
  be: { slug: "belgium", tz: "Europe/Brussels", service: "KMI-IRM" },
  bg: { slug: "bulgaria", tz: "Europe/Sofia", service: "NIMH" },
  ch: { slug: "switzerland", tz: "Europe/Zurich", service: "MeteoSwiss" },
  cy: { slug: "cyprus", tz: "Asia/Nicosia", service: "Cyprus Department of Meteorology" },
  de: { tz: "Europe/Berlin", service: "Deutscher Wetterdienst" },
  ee: { slug: "estonia", tz: "Europe/Tallinn", service: "Estonian Environment Agency" },
  es: { slug: "spain", tz: "Europe/Madrid", service: "AEMET" },
  fr: { slug: "france", tz: "Europe/Paris", service: "Météo-France" },
  gr: { slug: "greece", tz: "Europe/Athens", service: "HNMS" },
  hr: { slug: "croatia", tz: "Europe/Zagreb", service: "DHMZ" },
  hu: { slug: "hungary", tz: "Europe/Budapest", service: "HungaroMet" },
  ie: { slug: "ireland", tz: "Europe/Dublin", service: "Met Éireann" },
  is: { slug: "iceland", tz: "Atlantic/Reykjavik", service: "Icelandic Met Office" },
  it: { slug: "italy", tz: "Europe/Rome", service: "Aeronautica Militare" },
  lt: { slug: "lithuania", tz: "Europe/Vilnius", service: "LHMT" },
  lu: { slug: "luxembourg", tz: "Europe/Luxembourg", service: "MeteoLux" },
  lv: { slug: "latvia", tz: "Europe/Riga", service: "LVĢMC" },
  md: { slug: "moldova", tz: "Europe/Chisinau" },
  me: { slug: "montenegro", tz: "Europe/Podgorica", service: "ZHMS" },
  mk: { slug: "republic-of-north-macedonia", tz: "Europe/Skopje" },
  mt: { slug: "malta", tz: "Europe/Malta", service: "Malta Meteorological Office" },
  nl: { slug: "netherlands", tz: "Europe/Amsterdam", service: "KNMI" },
  pl: { slug: "poland", tz: "Europe/Warsaw", service: "IMGW-PIB" },
  pt: { slug: "portugal", tz: "Europe/Lisbon", service: "IPMA" },
  ro: { slug: "romania", tz: "Europe/Bucharest", service: "ANM" },
  rs: { slug: "serbia", tz: "Europe/Belgrade", service: "RHMSS" },
  si: { slug: "slovenia", tz: "Europe/Ljubljana", service: "ARSO" },
  sk: { slug: "slovakia", tz: "Europe/Bratislava", service: "SHMÚ" },
  ua: { slug: "ukraine", tz: "Europe/Kyiv" },
  uk: { slug: "united-kingdom", tz: "Europe/London", service: "Met Office" },
};

/**
 * Källans språk: engelska (MeteoAlarm har en-GB i alla länder, kollat
 * 2026-11-30; Tyskland via DWD:s engelska CAP, annars tyskan som finns).
 */
export const europeLang = () => "en-GB";

// Områdena och gränserna tolkas först när en punkt ligger i landets ruta,
// och sparas sedan så länge isolatet lever.
const parsedAreas = new Map();
const parsedOutlines = new Map();

/** Landets områden: {alias, sea: Set(havets koder), areas: Map(kod → {name, polygons, box})}. */
function areasOf(country) {
  let a = parsedAreas.get(country);
  if (!a) {
    const raw = JSON.parse(AREAS[country].json);
    a = {
      alias: raw.alias,
      sea: new Set(raw.sea),
      areas: new Map(Object.entries(raw.areas).map(([code, [name, polygons]]) => [code, { name, polygons, box: flatBox(polygons) }])),
    };
    // Ett alias (Irlands FIPS-kod) pekar på området: koderna vid punkten
    // får båda.
    a.aliasesOf = new Map();
    for (const [alias, code] of Object.entries(a.alias)) {
      if (!a.aliasesOf.has(code)) a.aliasesOf.set(code, []);
      a.aliasesOf.get(code).push(alias);
    }
    parsedAreas.set(country, a);
  }
  return a;
}

function outlineOf(country) {
  let o = parsedOutlines.get(country);
  if (!o) {
    const polygons = JSON.parse(OUTLINES[country].json);
    o = { polygons, box: flatBox(polygons) };
    parsedOutlines.set(country, o);
  }
  return o;
}

/** Rutan runt platta ytor (tusendels grader): [syd, nord, väst, öst]. */
function flatBox(polygons) {
  let s = Infinity, n = -Infinity, w = Infinity, e = -Infinity;
  for (const rings of polygons) {
    const r = rings[0];
    for (let i = 0; i + 1 < r.length; i += 2) {
      if (r[i] < w) w = r[i];
      if (r[i] > e) e = r[i];
      if (r[i + 1] < s) s = r[i + 1];
      if (r[i + 1] > n) n = r[i + 1];
    }
  }
  return [s, n, w, e];
}

function inFlat(polygons, box, x, y) {
  if (y < box[0] || y > box[1] || x < box[2] || x > box[3]) return false;
  for (const rings of polygons) {
    if (!inFlatRing(rings[0], x, y)) continue;
    if (rings.slice(1).some((r) => inFlatRing(r, x, y))) continue;
    return true;
  }
  return false;
}

function inFlatRing(r, x, y) {
  let inside = false;
  const n = r.length;
  for (let i = 0, j = n - 2; i < n; j = i, i += 2) {
    const xi = r[i], yi = r[i + 1], xj = r[j], yj = r[j + 1];
    if (yi > y !== yj > y && x < ((xj - xi) * (y - yi)) / (yj - yi) + xi) inside = !inside;
  }
  return inside;
}

/** Kortaste avståndet (km) från punkten till ytornas kanter, plant runt punkten. */
function flatDistanceKm(polygons, x, y, k) {
  let best = Infinity;
  for (const rings of polygons) {
    for (const r of rings) {
      for (let i = 0; i + 3 < r.length; i += 2) {
        const ax = (r[i] - x) * k, ay = (r[i + 1] - y) * 0.1112;
        const bx = (r[i + 2] - x) * k, by = (r[i + 3] - y) * 0.1112;
        const dx = bx - ax, dy = by - ay, length = dx * dx + dy * dy;
        const t = length === 0 ? 0 : Math.min(1, Math.max(0, -(ax * dx + ay * dy) / length));
        const d = Math.hypot(ax + t * dx, ay + t * dy);
        if (d < best) best = d;
      }
    }
  }
  return best;
}

/**
 * Länderna vid [lat], [lon] och områdena där: Map(land → Set(koder)); för
 * länder med bara gränsen en tom mängd. Tom Map utanför (Norden, Tjeckien,
 * havet).
 */
export function europeAt(lat, lon) {
  const x = Math.round(lon * 1000), y = Math.round(lat * 1000);
  // Rutorna lite större, för närmaste område inom NEAR_KM.
  const dy = NEAR_KM * 9, dx = dy / Math.max(0.2, Math.cos((lat * Math.PI) / 180));
  const near = (box) => y >= box[0] - dy && y <= box[1] + dy && x >= box[2] - dx && x <= box[3] + dx;
  const found = new Map();
  const candidates = [];
  for (const [country, { box }] of Object.entries(AREAS)) {
    if (!near(box)) continue;
    const a = areasOf(country);
    candidates.push([country, a]);
    for (const [code, area] of a.areas) {
      if (!inFlat(area.polygons, area.box, x, y)) continue;
      if (!found.has(country)) found.set(country, new Set());
      found.get(country).add(code);
      for (const alias of a.aliasesOf.get(code) ?? []) found.get(country).add(alias);
    }
  }
  const outlines = [];
  for (const [country, { box }] of Object.entries(OUTLINES)) {
    if (!near(box)) continue;
    const o = outlineOf(country);
    outlines.push([country, o]);
    if (inFlat(o.polygons, o.box, x, y)) found.set(country, new Set());
  }
  if (found.size) return found;
  // Utanför alla: närmaste område (eller gräns) inom NEAR_KM.
  const k = 0.1112 * Math.cos((lat * Math.PI) / 180);
  let best = null, bestKm = NEAR_KM;
  for (const [country, a] of candidates) {
    for (const [code, area] of a.areas) {
      if (!near(area.box)) continue;
      const km = flatDistanceKm(area.polygons, x, y, k);
      if (km < bestKm) [best, bestKm] = [[country, [code, ...(a.aliasesOf.get(code) ?? [])]], km];
    }
  }
  for (const [country, o] of outlines) {
    const km = flatDistanceKm(o.polygons, x, y, k);
    if (km < bestKm) [best, bestKm] = [[country, []], km];
  }
  if (best) found.set(best[0], new Set(best[1]));
  return found;
}

/**
 * Namnet på platsens område ur varningens koder (det första som finns vid
 * punkten): flödets namn ([names]) om det finns, annars områdets.
 */
export function europeAreaName(country) {
  return (codes, codesAt, names) => {
    const a = AREAS[country] ? areasOf(country) : null;
    for (const c of codes) {
      if (!codesAt.has(c)) continue;
      const name = names?.[c] ?? a?.areas.get(a.alias[c] ?? c)?.name;
      if (name) return name;
    }
    return null;
  };
}

/** Flödet för [country] till fetchFeed: adressen och tolkningen. */
export function europeFeed(country, now) {
  const c = COUNTRIES[country];
  if (country === "ch") {
    return {
      url: "https://feeds.meteoalarm.org/feeds/meteoalarm-legacy-atom-switzerland",
      parse: (text) => parseSwissAtom(text, now),
    };
  }
  const a = AREAS[country] ? areasOf(country) : null;
  return {
    url: `https://feeds.meteoalarm.org/api/v1/warnings/feeds-${c.slug}`,
    parse: (text) =>
      parseMeteoAlarm(JSON.parse(text), {
        country,
        known: (code) => !!a && (a.areas.has(code) || code in a.alias),
        sea: (code) => !!a && a.sea.has(code),
        source: c.service ?? null,
        tz: c.tz,
        now,
        langs: ["en"],
      }),
  };
}

/** MeteoAlarms typer i Schweiz Atom-titlar ("Yellow Snow-ice Warning issued for …"). */
const SWISS_TYPES = {
  wind: 1,
  "snow-ice": 2,
  thunderstorm: 3,
  fog: 4,
  "high-temperature": 5,
  "low-temperature": 6,
  coastalevent: 7,
  "forest-fire": 8,
  avalanches: 9,
  rain: 10,
  flooding: 12,
  "rain-flood": 13,
};

const SEVERITY = { Moderate: 1, Severe: 2, Extreme: 3 };

/**
 * Schweiz Atom-flöde → samma form som parseMeteoAlarm, en yta per varning,
 * men utan text: cap är adressen till varningens CAP (swissTexts).
 */
export function parseSwissAtom(xml, now = 0) {
  const shapes = new Map();
  const out = [];
  for (const entry of xml.split("<entry>").slice(1)) {
    if (tag(entry, "cap:status") !== "Actual" || tag(entry, "cap:message_type") === "Cancel") continue;
    const expires = tag(entry, "cap:expires") ?? null;
    if (Date.parse(expires ?? "") < now) continue;
    // "Yellow Snow-ice Warning issued for Switzerland - Fürstenland"
    const title = decode(tag(entry, "title") ?? "");
    const m = /^(\w+) (.+?) Warning/.exec(title);
    const level = LEVELS[m?.[1]?.toLowerCase()] ?? SEVERITY[tag(entry, "cap:severity")];
    if (!level) continue;
    const kind = SWISS_TYPES[m?.[2]?.toLowerCase()];
    const polygons = [];
    for (const part of entry.split("<cap:polygon>").slice(1)) {
      const text = part.slice(0, part.indexOf("</cap:polygon>"));
      let ring = shapes.get(text);
      if (!ring) {
        ring = thin(fmiRing(text));
        shapes.set(text, ring);
      }
      if (ring.length >= 3) polygons.push([ring]);
    }
    if (!polygons.length) continue;
    const area = clean(decode(tag(entry, "cap:areaDesc") ?? ""));
    const cap = /type="application\/cap\+xml" href="([^"]+)"/.exec(entry)?.[1] ?? null;
    out.push({
      id: `ch-${kind || "x"}-${hash(area)}`,
      source: COUNTRIES.ch.service,
      level,
      type: METEOALARM_TYPES[kind] ?? null,
      event: { en: clean(decode(tag(entry, "cap:event") ?? "")) },
      area: { en: area },
      headline: {},
      issued: tag(entry, "cap:sent") ?? null,
      start: tag(entry, "cap:onset") ?? tag(entry, "cap:effective") ?? null,
      end: expires,
      sections: [],
      note: "meteoalarm",
      tz: COUNTRIES.ch.tz,
      cap,
      polygons,
      bbox: boxOf(polygons),
    });
  }
  return out;
}

/**
 * Schweiz varning i CAP (XML, en/de/fr/it/rm) → {headline, sections} på
 * engelska. MeteoSwiss skriver allt i beskrivningen, som punkter med
 * etikett ("- Possible impacts: …", "- Recommendations for action: …",
 * "- Type of the danger: …", "- Fresh snow:" med mängden på nästa rad):
 * effekterna och råden får appens egna rubriker, resten står under "Vad
 * händer?" med sin etikett.
 */
export function parseSwissCap(xml) {
  const infos = xml.split("<info>").slice(1);
  const info = infos.find((i) => /^en/.test(tag(i, "language") ?? "")) ?? infos[0];
  if (!info) return null;
  const items = [];
  for (const line of decode(tag(info, "description") ?? "").split("\n")) {
    if (/^\s*-/.test(line)) items.push(line.replace(/^\s*-\s*/, ""));
    else if (items.length) items[items.length - 1] = `${items.at(-1)} ${line.trim()}`.trim();
    else if (line.trim()) items.push(line.trim());
  }
  const parts = { HAPPENS: [], AFFECT: [], ADVICE: [] };
  const upper = (t) => t.charAt(0).toUpperCase() + t.slice(1);
  for (const item of items) {
    const m = /^([^:]{1,40}):\s*(.*)$/s.exec(item);
    const label = m?.[1].trim().toLowerCase() ?? "";
    const rest = (m ? m[2] : item).trim();
    if (!rest) continue;
    if (label.startsWith("possible impacts")) parts.AFFECT.push(upper(rest));
    else if (label.startsWith("recommendations")) parts.ADVICE.push(upper(rest));
    else if (!m || label.startsWith("type of the danger")) parts.HAPPENS.push(upper(rest));
    else parts.HAPPENS.push(`${m[1].trim()}: ${rest}`);
  }
  if (!parts.ADVICE.length) parts.ADVICE.push(decode(tag(info, "instruction") ?? ""));
  return {
    headline: { en: decode(tag(info, "headline") ?? "").trim() },
    sections: sections(Object.entries(parts).map(([code, lines]) => [code, { en: lines.join("\n") }])),
  };
}

/** DWD:s EC_GROUP → typen. */
const DWD_TYPES = {
  THUNDERSTORM: "thunder",
  WIND: "wind",
  TORNADO: "wind",
  RAIN: "rain",
  HAIL: "thunder",
  SNOWFALL: "snowfall",
  SNOWDRIFT: "blowingSnow",
  FOG: "fog",
  FROST: "frost",
  SLIPPERINESS: "ice",
  GLAZE: "ice",
  THAW: "flood",
  HEAT: "heat",
};

/** DWD:s nivåer som DWD själva för över dem till MeteoAlarm (kollat 2026-11-23). */
const DWD_LEVELS = { Minor: 1, Moderate: 2, Severe: 3, Extreme: 3 };

/** DWD:s WFS-fråga för punkten: kommunen som innehåller den, utan ytan. */
export function dwdUrl(lat, lon) {
  const q = new URLSearchParams({
    service: "WFS",
    version: "2.0.0",
    request: "GetFeature",
    typeName: "dwd:Warnungen_Gemeinden",
    outputFormat: "application/json",
    CQL_FILTER: `CONTAINS(THE_GEOM,POINT(${lat} ${lon}))`,
    propertyName: [
      "AREADESC", "WARNCELLID", "IDENTIFIER", "SENT", "STATUS", "MSGTYPE", "EVENT", "SEVERITY",
      "EC_GROUP", "EC_II", "EFFECTIVE", "ONSET", "EXPIRES", "HEADLINE", "DESCRIPTION", "INSTRUCTION",
    ].join(","),
  });
  return `https://maps.dwd.de/geoserver/dwd/ows?${q}`;
}

/**
 * DWD:s svar för punkten → samma form som parseMeteoAlarm, redan bara
 * punktens (inga koder eller ytor: matches). "LEICHTER SCHNEEFALL" blir
 * "Leichter Schneefall", som visas när typen inte är känd.
 */
export function parseDwd(json, now = 0) {
  const out = [];
  const seen = new Set();
  for (const f of json.features ?? []) {
    const p = f.properties ?? {};
    if (p.STATUS !== "Actual" || p.MSGTYPE === "Cancel" || seen.has(p.IDENTIFIER)) continue;
    if (Date.parse(p.EXPIRES ?? "") < now) continue;
    const level = DWD_LEVELS[p.SEVERITY];
    if (!level) continue;
    seen.add(p.IDENTIFIER);
    const group = String(p.EC_GROUP ?? "").split(";")[0];
    // Versal först i varje ord, utom förkortningar ("UV-INDEX" → "UV-Index").
    const event = String(p.EVENT ?? "").replace(/\p{L}+/gu, (word) => (word.length <= 2 ? word : word[0] + word.slice(1).toLowerCase()));
    out.push({
      // DWD:s identifier är densamma i alla kommuner som varningen gäller,
      // men ny när den uppdateras: typen och kommunen håller ihop den.
      id: `de-${group || "x"}-${hash(String(p.AREADESC ?? ""))}`,
      source: COUNTRIES.de.service,
      level,
      type: DWD_TYPES[group] ?? null,
      event: { "de-DE": event },
      area: { "de-DE": clean(p.AREADESC ?? "") },
      headline: { "de-DE": String(p.HEADLINE ?? "").trim() },
      issued: p.SENT ?? null,
      start: p.ONSET ?? p.EFFECTIVE ?? null,
      end: p.EXPIRES ?? null,
      sections: sections([
        ["HAPPENS", { "de-DE": p.DESCRIPTION }],
        ["ADVICE", { "de-DE": p.INSTRUCTION }],
      ]),
      note: "dwd",
      tz: COUNTRIES.de.tz,
      matches: true,
      // För att hitta samma varning i den engelska CAP:en (dwdEnglish).
      stamp: dwdStamp(p.IDENTIFIER),
      cell: p.WARNCELLID != null ? String(p.WARNCELLID) : null,
      ii: p.EC_II != null ? String(p.EC_II) : null,
    });
  }
  return out;
}

/** DWD:s CAP-arkiv på engelska: Tysklands alla gällande varningar, en fil per varning. */
export const DWD_EN_URL =
  "https://opendata.dwd.de/weather/alerts/cap/COMMUNEUNION_DWD_STAT/" +
  "Z_CAP_C_EDZW_LATEST_PVW_STATUS_PREMIUMDWD_COMMUNEUNION_EN.zip";

/**
 * Den engelska texten till DWD-varningarna i [list] (parseDwd) ur
 * CAP-filerna [files] (unzip): samma kommun (WARNCELLID), samma händelse
 * (II) och samma start. Varningar utan träff behåller bara tyskan.
 */
export function addDwdEnglish(list, files) {
  return list.map((w) => {
    if (!w.cell || !w.ii) return w;
    const needle = `<value>${w.cell}</value>`;
    for (const xml of files) {
      if (!xml.includes(needle)) continue;
      const cut = xml.indexOf("<area>");
      const info = cut < 0 ? xml : xml.slice(0, cut);
      if (param(info, "II") !== w.ii) continue; // eventCode II: DWD:s händelsenummer
      const onset = Date.parse(tag(info, "onset") ?? tag(info, "effective") ?? "");
      if (Date.parse(w.start ?? "") !== onset) continue;
      const en = (name) => decode(tag(info, name) ?? "").trim();
      const event = en("event");
      const german = Object.fromEntries(w.sections);
      // Kommunens namn i CAP:en är utskrivet ("München-Altstadt-Lehel"),
      // WFS:ens förkortat ("M-Altst./Lehel").
      const at = xml.indexOf(needle);
      const name = clean(decode(xml.slice(xml.lastIndexOf("<areaDesc>", at), at).match(/<areaDesc>([^<]*)</)?.[1] ?? ""));
      return {
        ...w,
        area: { ...w.area, ...(name ? { "en-GB": name } : {}) },
        event: { ...w.event, ...(event ? { "en-GB": event[0].toUpperCase() + event.slice(1) } : {}) },
        headline: { ...w.headline, ...(en("headline") ? { "en-GB": en("headline") } : {}) },
        sections: sections([
          ["HAPPENS", { ...german.HAPPENS, "en-GB": en("description") }],
          ["ADVICE", { ...german.ADVICE, "en-GB": en("instruction") }],
        ]),
      };
    }
    return w;
  });
}

/**
 * DWD-varningens tidsstämpel ur dess id ("2.49.0.0.276.0.DWD.PVW.<ms>.<uuid>.DEU"):
 * samma i alla språk och i CAP-filens namn, så bara de filerna behöver
 * packas upp (hela arkivet, 3–4 MB, tar 10–40 ms).
 */
export const dwdStamp = (id) => /\.PVW\.(\d+)\./.exec(id ?? "")?.[1] ?? null;

/**
 * Ett zip-arkivs filer (bara "stored" och "deflate", som DWD:s):
 * [{name, read}], där read() packar upp filen till text först när den
 * behövs. Workern har inga beroenden, så läsaren är egen.
 */
export function zipEntries(buffer) {
  const b = new Uint8Array(buffer);
  const v = new DataView(b.buffer, b.byteOffset, b.byteLength);
  let end = b.length - 22;
  while (end >= 0 && v.getUint32(end, true) !== 0x06054b50) end--;
  if (end < 0) throw new Error("inte zip");
  const count = v.getUint16(end + 10, true);
  let p = v.getUint32(end + 16, true);
  const out = [];
  for (let i = 0; i < count; i++) {
    if (v.getUint32(p, true) !== 0x02014b50) throw new Error("trasig katalog");
    const method = v.getUint16(p + 10, true);
    const size = v.getUint32(p + 20, true);
    const nameLen = v.getUint16(p + 28, true);
    const name = new TextDecoder().decode(b.subarray(p + 46, p + 46 + nameLen));
    const local = v.getUint32(p + 42, true);
    const start = local + 30 + v.getUint16(local + 26, true) + v.getUint16(local + 28, true);
    const data = b.subarray(start, start + size);
    if (method === 0 || method === 8) {
      out.push({
        name,
        read: async () => new TextDecoder().decode(method === 0 ? data : await inflateRaw(data)),
      });
    }
    p += 46 + nameLen + v.getUint16(p + 30, true) + v.getUint16(p + 32, true);
  }
  return out;
}

/** Alla filerna i arkivet som text (testerna). */
export const unzip = async (buffer) => Promise.all(zipEntries(buffer).map((e) => e.read()));

async function inflateRaw(data) {
  const stream = new Blob([data]).stream().pipeThrough(new DecompressionStream("deflate-raw"));
  return new Uint8Array(await new Response(stream).arrayBuffer());
}

