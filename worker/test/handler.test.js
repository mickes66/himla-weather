// Workern med låtsade källor och cache: node --test
import assert from "node:assert/strict";
import { test } from "node:test";

import { readFileSync } from "node:fs";

import { coarse, forgetDenmark, forgetFinland, forgetNorway, handle, USER_AGENT } from "../src/handler.js";
import { satCovers } from "../src/satellite.js";

/** Cache i minnet som Cloudflares (match/put på URL, max-age räknas). */
function memoryCache() {
  const items = new Map();
  return {
    items,
    async match(key) {
      const item = items.get(key.url);
      if (!item || Date.now() > item.until) return undefined;
      return new Response(item.body, { status: item.status, headers: item.headers });
    },
    async put(key, response) {
      const age = Number(/max-age=(\d+)/.exec(response.headers.get("Cache-Control"))?.[1] ?? 0);
      items.set(key.url, {
        body: await response.text(),
        status: response.status,
        headers: response.headers,
        until: Date.now() + age * 1000,
      });
    },
  };
}

/** Källorna utåt: sparar anropen och svarar med `answer(url, init)`. */
function upstream(answer) {
  const calls = [];
  const net = async (url, init = {}) => {
    calls.push({ url: String(url), init });
    return answer(String(url), init);
  };
  return { calls, net };
}

function context() {
  const waits = [];
  return { waits, waitUntil: (p) => waits.push(p), done: () => Promise.all(waits) };
}

async function call(path, { method = "GET", headers = {}, body, env = {}, net, cache }) {
  const ctx = context();
  const response = await handle(
    new Request(`https://api.himlaweather.com${path}`, { method, headers, body }),
    env, ctx, { fetch: net, cache },
  );
  await ctx.done();
  return response;
}

test("coarse avrundar som appen", () => {
  assert.equal(coarse(59.37123), 59.37);
  assert.equal(coarse(16.5089), 16.51);
});

test("nowcast: avrundar, anger appen, cachar till Expires och svarar 304", async () => {
  const cache = memoryCache();
  const expires = new Date(Date.now() + 120_000).toUTCString();
  const modified = "Fri, 30 Oct 2026 12:00:00 GMT";
  const { calls, net } = upstream(() => new Response('{"type":"Feature"}', {
    headers: { Expires: expires, "Last-Modified": modified },
  }));
  const first = await call("/v1/nowcast?lat=59.37123&lon=16.5089", { net, cache });
  assert.equal(first.status, 200);
  assert.equal(await first.text(), '{"type":"Feature"}');
  assert.equal(first.headers.get("Last-Modified"), modified);
  assert.equal(calls[0].url, "https://api.met.no/weatherapi/nowcast/2.0/complete?lat=59.37&lon=16.51");
  assert.equal(calls[0].init.headers["User-Agent"], USER_AGENT);

  // Grannen i samma ruta får cachen; MET frågas inte igen.
  const second = await call("/v1/nowcast?lat=59.3711&lon=16.5051", { net, cache });
  assert.equal(await second.text(), '{"type":"Feature"}');
  assert.equal(calls.length, 1);

  const unchanged = await call("/v1/nowcast?lat=59.37&lon=16.51", {
    headers: { "If-Modified-Since": modified }, net, cache,
  });
  assert.equal(unchanged.status, 304);
  assert.equal(calls.length, 1);
});

test("nowcast: utan Expires sparas inget, fel hos MET blir 502", async () => {
  const cache = memoryCache();
  let status = 200;
  const { calls, net } = upstream(() => new Response("{}", { status }));
  await call("/v1/nowcast?lat=59&lon=16", { net, cache });
  assert.equal(cache.items.size, 0);
  status = 503;
  const failed = await call("/v1/nowcast?lat=59&lon=16", { net, cache });
  assert.equal(failed.status, 502);
  assert.equal(calls.length, 2);
});

test("position saknas eller är orimlig: 400", async () => {
  const { net } = upstream(() => new Response("{}"));
  for (const q of ["", "?lat=59", "?lat=abc&lon=16", "?lat=95&lon=16"]) {
    const r = await call(`/v1/nowcast${q}`, { net, cache: memoryCache() });
    assert.equal(r.status, 400, q);
  }
});

test("roads: nyckeln från Workern, samma fråga som appen, cachad", async () => {
  const cache = memoryCache();
  const { calls, net } = upstream(() => new Response('{"RESPONSE":{}}'));
  const env = { TRAFIKVERKET_KEY: "hemlig" };
  const r = await call("/v1/roads?lat=59.371&lon=16.509", { env, net, cache });
  assert.equal(await r.text(), '{"RESPONSE":{}}');
  assert.equal(calls[0].url, "https://api.trafikinfo.trafikverket.se/v2/data.json");
  assert.match(calls[0].init.body, /authenticationkey="hemlig"/);
  assert.match(calls[0].init.body, /value="16.51 59.37" radius="30000m"/);
  assert.match(calls[0].init.body, /WeatherMeasurepoint" schemaversion="2.1"/);
  assert.match(calls[0].init.body, /<GT name="ConditionCode" value="1"\/>/);
  assert.match(calls[0].init.body, /<INCLUDE>ConditionText<\/INCLUDE>/);
  assert.match(calls[0].init.body, /<INCLUDE>Observation.Surface.Temperature.Value<\/INCLUDE>/);
  await call("/v1/roads?lat=59.37&lon=16.51", { env, net, cache });
  assert.equal(calls.length, 1);
  const noKey = await call("/v1/roads?lat=59&lon=16", { net, cache });
  assert.equal(noKey.status, 503);
});

/** Digitraffic och Trafikverket låtsade: de riktiga svaren kring Helsingfors (test/fixtures). */
function roadSources({ fintraffic = true } = {}) {
  const read = (name) => readFileSync(new URL(`fixtures/${name}`, import.meta.url), "utf8");
  return upstream((url) => {
    if (url.startsWith("https://api.trafikinfo.trafikverket.se/")) {
      return new Response(JSON.stringify({ RESPONSE: { RESULT: [
        { RoadCondition: [{ RoadNumber: "E 4", LocationText: "E 4 Haparanda - Kalix", ConditionCode: 2, ConditionText: "Besvärligt (risk för)" }] },
        { WeatherMeasurepoint: [] },
      ] } }));
    }
    if (!fintraffic) return new Response("", { status: 503 });
    if (url.endsWith("/forecast-sections-simple")) return new Response(read("fi_sections.json"), { headers: { ETag: 'W/"s1"' } });
    if (url.endsWith("/forecast-sections-simple/forecasts")) return new Response(read("fi_forecasts.json"), { headers: { ETag: 'W/"f1"' } });
    if (url.endsWith("/api/weather/v2/stations")) return new Response(read("fi_stations.json"));
    if (/\/stations\/\d+\/data$/.test(url)) {
      // Samma mätning för alla stationer, med tiden satt till nu (inte gammal).
      const data = JSON.parse(read("fi_station_1001.json"));
      for (const v of data.sensorValues) v.measuredTime = new Date().toISOString();
      return new Response(JSON.stringify(data));
    }
    return new Response("", { status: 404 });
  });
}

test("roads fi=1 i Helsingfors: bara Fintraffic, i Trafikverkets form, utan platsen", async () => {
  forgetFinland();
  const cache = memoryCache();
  const { calls, net } = roadSources();
  const env = { TRAFIKVERKET_KEY: "hemlig" };
  const r = await call("/v1/roads?lat=60.171&lon=24.941&fi=1", { env, net, cache });
  assert.equal(r.status, 200);
  const body = await r.json();
  assert.deepEqual(body.RESPONSE.SOURCES, ["Fintraffic"]);
  const [roads, stations] = body.RESPONSE.RESULT;
  assert.ok(roads.RoadCondition.some((s) => s.RoadNumber === "Vt 1" && s.ConditionCode === 3 && s.Cause === "Snö"));
  assert.equal(stations.WeatherMeasurepoint.length, 3);
  assert.equal(stations.WeatherMeasurepoint[0].Name, "Helsinki Lapinlahti");
  // Ingen fråga till Trafikverket, och Fintraffic får aldrig platsen: bara
  // listor för hela landet och stationer per id.
  assert.ok(!calls.some((c) => c.url.includes("trafikverket")));
  for (const c of calls) {
    assert.ok(!/60\.17|24\.94/.test(c.url), c.url);
    assert.equal(c.init.headers["Digitraffic-User"], "HimlaVader");
  }
  assert.equal(calls.length, 3 + 3);
  // Samma ruta igen: ur cachen, inga nya anrop.
  await call("/v1/roads?lat=60.17&lon=24.94&fi=1", { env, net, cache });
  assert.equal(calls.length, 6);
  // Grannrutan: listorna är redan hämtade; bara en station som inte var
  // bland de tre närmaste förut kan tillkomma.
  await call("/v1/roads?lat=60.18&lon=24.94&fi=1", { env, net, cache });
  const lists = calls.filter((c) => !/\/stations\/\d+\/data$/.test(c.url));
  assert.equal(lists.length, 3);
  assert.ok(calls.length <= 9);
});

test("roads fi=1 vid Haparanda: både Trafikverket och Fintraffic", async () => {
  forgetFinland();
  const { calls, net } = roadSources();
  const r = await call("/v1/roads?lat=65.84&lon=24.15&fi=1", { env: { TRAFIKVERKET_KEY: "k" }, net, cache: memoryCache() });
  const body = await r.json();
  assert.ok(calls.some((c) => c.url.includes("trafikverket")));
  assert.ok(calls.some((c) => c.url.includes("digitraffic")));
  assert.equal(body.RESPONSE.RESULT[0].RoadCondition[0].RoadNumber, "E 4");
  assert.deepEqual(body.RESPONSE.SOURCES, ["Trafikverket"]); // utklippet har inget kring Torneå
});

test("roads fi=1 i Eskilstuna bara Trafikverket, utomlands inga anrop alls", async () => {
  forgetFinland();
  const { calls, net } = roadSources();
  const env = { TRAFIKVERKET_KEY: "k" };
  const se = await (await call("/v1/roads?lat=59.37&lon=16.51&fi=1", { env, net, cache: memoryCache() })).json();
  assert.deepEqual(se.RESPONSE.SOURCES, ["Trafikverket"]);
  assert.ok(!calls.some((c) => c.url.includes("digitraffic")));
  const before = calls.length;
  const madrid = await call("/v1/roads?lat=40.42&lon=-3.7&fi=1", { env, net, cache: memoryCache() });
  assert.equal(madrid.status, 200);
  assert.deepEqual(await madrid.json(), { RESPONSE: { RESULT: [], SOURCES: [] } });
  assert.equal(calls.length, before);
});

test("roads fi=1: Fintraffic nere i Finland ger 502, appen visar då ingen ruta", async () => {
  forgetFinland();
  const { net } = roadSources({ fintraffic: false });
  const r = await call("/v1/roads?lat=60.17&lon=24.94&fi=1", { env: {}, net, cache: memoryCache() });
  assert.equal(r.status, 502);
});

test("roads utan fi=1 (äldre appar): bara Trafikverket, även i Finland", async () => {
  forgetFinland();
  const { calls, net } = roadSources();
  const r = await call("/v1/roads?lat=60.17&lon=24.94", { env: { TRAFIKVERKET_KEY: "k" }, net, cache: memoryCache() });
  assert.equal(r.status, 200);
  assert.equal(calls.length, 1);
  assert.ok(calls[0].url.includes("trafikverket"));
  assert.equal((await r.json()).RESPONSE.SOURCES, undefined);
});

/** Vejdirektoratet låtsat: en token och de riktiga mätningarna, med tiden satt till nu. */
function danishSources({ down = false } = {}) {
  const xml = readFileSync(new URL("fixtures/dk_measurements.xml", import.meta.url), "utf8").replace(
    /<ns5:timeValue>[^<]+</g,
    `<ns5:timeValue>${new Date().toISOString()}<`,
  );
  return upstream((url) => {
    if (url.startsWith("https://login.microsoftonline.com/")) {
      return new Response(JSON.stringify({ access_token: "tok", expires_in: 3599 }));
    }
    if (url.startsWith("https://distribution.dataudveksler.app.vd.dk/")) {
      return down ? new Response("", { status: 503 }) : new Response(xml);
    }
    if (url.startsWith("https://api.trafikinfo.trafikverket.se/")) {
      return new Response(JSON.stringify({ RESPONSE: { RESULT: [{ RoadCondition: [] }, { WeatherMeasurepoint: [] }] } }));
    }
    return new Response("", { status: 404 });
  });
}

test("roads fi=1 i Hundested: Vejdirektoratets stationer, token och XML en gång", async () => {
  forgetDenmark();
  const cache = memoryCache();
  const { calls, net } = danishSources();
  const env = { VD_PASSWORD: "hemligt", TRAFIKVERKET_KEY: "k" };
  const r = await call("/v1/roads?lat=55.96&lon=11.92&fi=1", { env, net, cache });
  assert.equal(r.status, 200);
  const body = (await r.json()).RESPONSE;
  assert.ok(body.SOURCES.includes("Vejdirektoratet"));
  const stations = body.RESULT.flatMap((x) => x.WeatherMeasurepoint ?? []);
  const hundested = stations.find((s) => s.Name === "Hundested");
  assert.equal(hundested.Observation.Air.Dewpoint.Value, -3.3);
  // Token med lösenordet, sedan XML:en med token; ingen position någonstans.
  const token = calls.find((c) => c.url.startsWith("https://login.microsoftonline.com/"));
  assert.match(token.init.body, /client_secret=hemligt/);
  const data = calls.filter((c) => c.url.startsWith("https://distribution."));
  assert.equal(data.length, 1);
  assert.equal(data[0].init.headers.Authorization, "Bearer tok");
  // Hundested ligger för långt från Sverige för Trafikverket.
  assert.ok(!calls.some((c) => c.url.includes("trafikverket")));
  for (const c of calls) assert.ok(!/55\.96|11\.92/.test(c.url + (c.init?.body ?? "")), c.url);
  // Grannrutan: stationerna och XML:en finns redan, ingen ny hämtning.
  await call("/v1/roads?lat=55.95&lon=11.93&fi=1", { env, net, cache });
  assert.equal(calls.filter((c) => c.url.startsWith("https://distribution.")).length, 1);
  assert.equal(calls.filter((c) => c.url.startsWith("https://login.")).length, 1);
});

test("roads fi=1 i Enslev: is på vägbanan som Surface.State", async () => {
  forgetDenmark();
  const { net } = danishSources();
  const r = await call("/v1/roads?lat=56.43&lon=10.82&fi=1", { env: { VD_PASSWORD: "x" }, net, cache: memoryCache() });
  const stations = (await r.json()).RESPONSE.RESULT.flatMap((x) => x.WeatherMeasurepoint ?? []);
  assert.equal(stations.find((s) => s.Name === "Enslev").Observation.Surface.State, "Is");
});

test("roads fi=1 i Göteborg: ingen dansk station inom 25 km, ingen fråga dit", async () => {
  forgetDenmark();
  const { calls, net } = danishSources();
  await call("/v1/roads?lat=57.71&lon=11.97&fi=1", { env: { VD_PASSWORD: "x", TRAFIKVERKET_KEY: "k" }, net, cache: memoryCache() });
  assert.ok(!calls.some((c) => c.url.includes("dataudveksler") || c.url.includes("microsoftonline")));
});

test("roads fi=1 i Danmark utan lösenord, eller med Vejdirektoratet nere", async () => {
  forgetDenmark();
  const { calls, net } = danishSources();
  const none = await call("/v1/roads?lat=55.96&lon=11.92&fi=1", { env: {}, net, cache: memoryCache() });
  assert.deepEqual((await none.json()).RESPONSE.SOURCES, []);
  assert.equal(calls.length, 0);
  forgetDenmark();
  const down = danishSources({ down: true });
  const r = await call("/v1/roads?lat=55.96&lon=11.92&fi=1", { env: { VD_PASSWORD: "x" }, net: down.net, cache: memoryCache() });
  assert.equal(r.status, 502);
});

/** Statens vegvesen låtsat: de riktiga mätningarna, med tiden satt till nu. */
function norwegianSources({ status = 200 } = {}) {
  const xml = readFileSync(new URL("fixtures/no_measurements.xml", import.meta.url), "utf8").replace(
    /<ns6:timeValue>[^<]+</g,
    `<ns6:timeValue>${new Date().toISOString()}<`,
  );
  return upstream((url) => {
    if (url.startsWith("https://datex-server-get-v3-1.atlas.vegvesen.no/")) {
      if (status !== 200) return new Response("", { status });
      return new Response(xml, { headers: { "Last-Modified": "Sat, 12 Dec 2026 12:34:22 GMT" } });
    }
    return new Response("", { status: 404 });
  });
}

const NPRA = { NPRA_USER: "anv", NPRA_PASSWORD: "lösen" };

test("roads fi=1 på Saltfjellet: Statens vegvesens station med snö, XML:en en gång", async () => {
  forgetNorway();
  const cache = memoryCache();
  const { calls, net } = norwegianSources();
  const r = await call("/v1/roads?lat=66.56&lon=15.32&fi=1", { env: NPRA, net, cache });
  assert.equal(r.status, 200);
  const body = (await r.json()).RESPONSE;
  assert.deepEqual(body.SOURCES, ["Vegvesen"]);
  const stations = body.RESULT.flatMap((x) => x.WeatherMeasurepoint ?? []);
  const salt = stations.find((s) => s.Name === "E6 Saltfjellet");
  assert.equal(salt.Observation.Surface.State, "Snö");
  // Basic-inloggning, och ingen position någonstans.
  assert.equal(calls.length, 1);
  assert.equal(calls[0].init.headers.Authorization, `Basic ${Buffer.from("anv:lösen").toString("base64")}`);
  for (const c of calls) assert.ok(!/66\.56|15\.32/.test(c.url), c.url);
  // Grannrutan: XML:en finns redan, ingen ny hämtning.
  await call("/v1/roads?lat=66.55&lon=15.33&fi=1", { env: NPRA, net, cache });
  assert.equal(calls.length, 1);
});

test("roads fi=1 i Norge efter fem minuter: If-Modified-Since, 304 behåller filen", async (t) => {
  forgetNorway();
  const cache = memoryCache();
  const first = norwegianSources();
  await call("/v1/roads?lat=66.56&lon=15.32&fi=1", { env: NPRA, net: first.net, cache });
  const start = Date.now();
  t.mock.method(Date, "now", () => start + 6 * 60_000);
  const later = norwegianSources({ status: 304 });
  // En annan ruta (Grovfjord), så att stationen inte redan finns i cachen.
  const r = await call("/v1/roads?lat=68.54&lon=17.22&fi=1", { env: NPRA, net: later.net, cache });
  assert.equal(later.calls.length, 1);
  assert.equal(later.calls[0].init.headers["If-Modified-Since"], "Sat, 12 Dec 2026 12:34:22 GMT");
  const stations = (await r.json()).RESPONSE.RESULT.flatMap((x) => x.WeatherMeasurepoint ?? []);
  assert.equal(stations.find((s) => s.Name === "E10 Grovfjord vegkryss").Observation.Surface.State, "Is");
});

test("roads fi=1 i Stockholm: ingen norsk station inom 25 km, ingen fråga dit", async () => {
  forgetNorway();
  const { calls, net } = norwegianSources();
  await call("/v1/roads?lat=59.33&lon=18.07&fi=1", { env: NPRA, net, cache: memoryCache() });
  assert.ok(!calls.some((c) => c.url.includes("vegvesen")));
});

test("roads fi=1 i Norge utan inloggning, eller med Statens vegvesen nere", async () => {
  forgetNorway();
  const { calls, net } = norwegianSources();
  const none = await call("/v1/roads?lat=66.56&lon=15.32&fi=1", { env: {}, net, cache: memoryCache() });
  assert.deepEqual((await none.json()).RESPONSE.SOURCES, []);
  assert.equal(calls.length, 0);
  forgetNorway();
  const down = norwegianSources({ status: 503 });
  const r = await call("/v1/roads?lat=66.56&lon=15.32&fi=1", { env: NPRA, net: down.net, cache: memoryCache() });
  assert.equal(r.status, 502);
});

test("place: Nominatim med appens namn, cachad länge", async () => {
  const cache = memoryCache();
  const { calls, net } = upstream(() => new Response('{"address":{"town":"Eskilstuna"}}'));
  await call("/v1/place?lat=59.371&lon=16.509", { net, cache });
  await call("/v1/place?lat=59.37&lon=16.51", { net, cache });
  assert.equal(calls.length, 1);
  assert.equal(
    calls[0].url,
    "https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=59.37&lon=16.51&zoom=14&accept-language=sv",
  );
  assert.equal(calls[0].init.headers["User-Agent"], USER_AGENT);
  // På engelska: egen fråga och egen cache; okänt språk blir svenska.
  await call("/v1/place?lat=59.37&lon=16.51&lang=en", { net, cache });
  await call("/v1/place?lat=59.37&lon=16.51&lang=en", { net, cache });
  assert.equal(calls.length, 2);
  assert.ok(calls[1].url.endsWith("&accept-language=en"));
  await call("/v1/place?lat=59.37&lon=16.51&lang=xx", { net, cache });
  assert.equal(calls.length, 2);
  // Spanska (2.0.5): "Gotemburgo", inte "Göteborg".
  await call("/v1/place?lat=59.37&lon=16.51&lang=es", { net, cache });
  assert.equal(calls.length, 3);
  assert.ok(calls[2].url.endsWith("&accept-language=es"));
});

test("feedback: mejl till mottagaren med versionen, tom/lång text och för många stoppas", async () => {
  const sent = [];
  let allowed = true;
  let fail = false;
  class EmailMessage {
    constructor(from, to, raw) {
      Object.assign(this, { from, to, raw });
    }
  }
  const env = {
    FEEDBACK_ADDRESS: "utvecklaren@example.com",
    FEEDBACK_MAIL: {
      send: async (m) => {
        if (fail) throw new Error("nej");
        sent.push(m);
      },
    },
    FEEDBACK_LIMIT: { limit: async () => ({ success: allowed }) },
  };
  const send = async (body, headers = {}) => {
    const ctx = context();
    return handle(
      new Request("https://api.himlaweather.com/v1/feedback", { method: "POST", body, headers }),
      env, ctx, { fetch: () => assert.fail("inget anrop utåt"), cache: memoryCache(), EmailMessage },
    );
  };

  const ok = await send("Bra app! Åäö och en lång rad ".repeat(5), { "X-Version": "1.5.0-alpha" });
  assert.equal(ok.status, 200);
  const m = sent[0];
  assert.equal(m.from, "feedback@himlaweather.com");
  assert.equal(m.to, "utvecklaren@example.com");
  const [head, text] = m.raw.split("\r\n\r\n");
  const subject = /Subject: =\?UTF-8\?B\?(.+)\?=/.exec(head)[1];
  assert.equal(Buffer.from(subject, "base64").toString(), "Himla Väder feedback 1.5.0-alpha");
  assert.match(head, /To: utvecklaren@example.com/);
  assert.ok(text.split("\r\n").every((line) => line.length <= 76));
  assert.equal(Buffer.from(text.replace(/\r\n/g, ""), "base64").toString(), "Bra app! Åäö och en lång rad ".repeat(5).trim());

  const odd = await send("Hej", { "X-Version": "1.5 <b>beta</b>" });
  assert.equal(odd.status, 200);
  assert.match(Buffer.from(/Subject: =\?UTF-8\?B\?(.+)\?=/.exec(sent[1].raw)[1], "base64").toString(), /feedback 1.5bbetab$/);

  assert.equal((await send("   ")).status, 400);
  assert.equal((await send("x".repeat(4001))).status, 400);
  fail = true;
  assert.equal((await send("Går inte")).status, 502);
  fail = false;
  allowed = false;
  assert.equal((await send("Igen")).status, 429);
  assert.equal(sent.length, 2);

  const missing = await handle(
    new Request("https://api.himlaweather.com/v1/feedback", { method: "POST", body: "Hej" }),
    {}, context(), { cache: memoryCache(), EmailMessage },
  );
  assert.equal(missing.status, 503);
  // Bindningen finns men inte hemligheten med adressen: inget skickas.
  const noAddress = await handle(
    new Request("https://api.himlaweather.com/v1/feedback", { method: "POST", body: "Hej" }),
    { FEEDBACK_MAIL: env.FEEDBACK_MAIL }, context(), { cache: memoryCache(), EmailMessage },
  );
  assert.equal(noAddress.status, 503);
  assert.equal(sent.length, 2);
});

test("okänd väg: 404", async () => {
  const { net } = upstream(() => new Response("{}"));
  assert.equal((await call("/", { net, cache: memoryCache() })).status, 404);
  assert.equal((await call("/v1/feedback", { net, cache: memoryCache() })).status, 404);
});

const json = (body, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });

test("clouds dk: senaste per station, ingen position, cachas 10 minuter", async () => {
  const cache = memoryCache();
  const { calls, net } = upstream(() =>
    json({
      features: [
        { geometry: { coordinates: [12.0, 55.5] }, properties: { stationId: "06180", observed: "2026-11-08T11:50:00Z", value: 60 } },
        { geometry: { coordinates: [12.0, 55.5] }, properties: { stationId: "06180", observed: "2026-11-08T12:00:00Z", value: 100 } },
        { geometry: { coordinates: [10.0, 56.0] }, properties: { stationId: "06070", observed: "2026-11-08T12:00:00Z", value: 25 } },
      ],
    }),
  );
  const r = await call("/v1/clouds?country=dk", { net, cache });
  assert.equal(r.status, 200);
  const { stations } = await r.json();
  assert.deepEqual(stations, [
    { id: "dk-06180", lat: 55.5, lon: 12.0, time: "2026-11-08T12:00:00Z", cloud: 100 },
    { id: "dk-06070", lat: 56.0, lon: 10.0, time: "2026-11-08T12:00:00Z", cloud: 25 },
  ]);
  assert.match(calls[0].url, /parameterId=cloud_cover&period=latest-hour/);
  await call("/v1/clouds?country=dk", { net, cache });
  assert.equal(calls.length, 1);
});

test("clouds fi: FMI:s XML, åttondelar till procent, NaN hoppas över", async () => {
  const el = (lat, lon, time, v) =>
    `<BsWfs:BsWfsElement gml:id="x"><BsWfs:Location><gml:Point><gml:pos>${lat} ${lon} </gml:pos></gml:Point></BsWfs:Location>` +
    `<BsWfs:Time>${time}</BsWfs:Time><BsWfs:ParameterName>n_man</BsWfs:ParameterName><BsWfs:ParameterValue>${v}</BsWfs:ParameterValue></BsWfs:BsWfsElement>`;
  const xml = `<wfs:FeatureCollection>${el("60.32", "24.96", "2026-11-08T11:00:00Z", "4.0")}` +
    `${el("60.32", "24.96", "2026-11-08T12:00:00Z", "8.0")}${el("61.0", "25.0", "2026-11-08T12:00:00Z", "NaN")}` +
    `${el("62.0", "26.0", "2026-11-08T12:00:00Z", "9.0")}</wfs:FeatureCollection>`;
  const { calls, net } = upstream(() => new Response(xml, { status: 200 }));
  const { stations } = await (await call("/v1/clouds?country=fi", { net, cache: memoryCache() })).json();
  assert.deepEqual(stations, [
    { id: "fi-60.32,24.96", lat: 60.32, lon: 24.96, time: "2026-11-08T12:00:00Z", cloud: 100 },
    { id: "fi-62.0,26.0", lat: 62.0, lon: 26.0, time: "2026-11-08T12:00:00Z", cloud: 100 },
  ]);
  assert.match(calls[0].url, /storedquery_id=fmi::observations::weather::simple/);
  assert.match(calls[0].url, /starttime=\d{4}-\d\d-\d\dT\d\d:00:00Z/);
});

test("clouds no: Frost med nyckeln, kända platser; utan nyckel 503", async () => {
  const { calls, net } = upstream(() =>
    json({
      data: [
        { sourceId: "SN18700:0", referenceTime: "2026-11-08T11:40:00.000Z", observations: [{ value: 6 }] },
        { sourceId: "SN18700:0", referenceTime: "2026-11-08T06:00:00.000Z", observations: [{ value: 2 }] },
        { sourceId: "SN99999:0", referenceTime: "2026-11-08T11:00:00.000Z", observations: [{ value: 8 }] },
      ],
    }),
  );
  const env = { FROST_CLIENT_ID: "abc" };
  const { stations } = await (await call("/v1/clouds?country=no", { net, env, cache: memoryCache() })).json();
  assert.deepEqual(stations, [
    { id: "no-SN18700", lat: 59.9423, lon: 10.72, time: "2026-11-08T11:40:00.000Z", cloud: 75 },
  ]);
  assert.equal(calls[0].init.headers.Authorization, `Basic ${btoa("abc:")}`);
  assert.equal(calls[0].init.headers["User-Agent"], USER_AGENT);
  const none = await call("/v1/clouds?country=no", { net, cache: memoryCache() });
  assert.equal(none.status, 503);
});

test("clouds: okänt land 400, källan nere 502 och inget sparas", async () => {
  const cache = memoryCache();
  const { net } = upstream(() => new Response("", { status: 500 }));
  assert.equal((await call("/v1/clouds?country=se", { net, cache })).status, 400);
  assert.equal((await call("/v1/clouds?country=dk", { net, cache })).status, 502);
  assert.equal(cache.items.size, 0);
});

test("satellite: ruta 0,1°, timbilden, punkten norrut, cachas till nästa timbild", async () => {
  const cache = memoryCache();
  const real = Date.now;
  Date.now = () => Date.parse("2026-11-25T14:50:00Z");
  try {
    const { calls, net } = upstream((url) => {
      const lat = Number(new URL(url).searchParams.get("BBOX").split(",")[0]);
      return json({ features: [{ properties: { GRAY_INDEX: lat > 59.4 ? 70 : 74 } }] });
    });
    const r = await call("/v1/satellite?lat=59.37123&lon=16.5089", { net, cache });
    assert.equal(r.status, 200);
    assert.deepEqual(await r.json(), { time: "2026-11-25T14:00:00Z", temp: -48.1, tempNorth: -49.8 });
    assert.equal(calls.length, 2);
    const q = new URL(calls[0].url).searchParams;
    assert.equal(q.get("LAYERS"), "mtg_fd:ir105_hrfi");
    assert.equal(q.get("TIME"), "2026-11-25T14:00:00Z");
    assert.equal(q.get("BBOX"), "59.35,16.45,59.45,16.55"); // rutan 59,4/16,5, inte telefonens position
    assert.equal(calls[0].init.headers["User-Agent"], USER_AGENT);
    await call("/v1/satellite?lat=59.41&lon=16.46", { net, cache }); // samma ruta
    assert.equal(calls.length, 2);
  } finally {
    Date.now = real;
  }
});

test("satellite: timbilden inte ute än → timmen före; ingen bild → 502", async () => {
  const real = Date.now;
  Date.now = () => Date.parse("2026-11-25T14:50:00Z");
  try {
    const { calls, net } = upstream((url) =>
      url.includes("T14%3A00") ? text200("<ServiceExceptionReport/>") : json({ features: [{ properties: { GRAY_INDEX: 195 } }] }),
    );
    const r = await call("/v1/satellite?lat=59.37&lon=16.51", { net, cache: memoryCache() });
    assert.deepEqual(await r.json(), { time: "2026-11-25T13:00:00Z", temp: 4.1, tempNorth: 4.1 });
    assert.equal(calls.length, 4);
    const none = upstream(() => text200("<ServiceExceptionReport/>"));
    const bad = await call("/v1/satellite?lat=59.37&lon=16.51", { net: none.net, cache: memoryCache() });
    assert.equal(bad.status, 502);
  } finally {
    Date.now = real;
  }
});

test("satellite: utanför satellitens bild svarar direkt utan EUMETSAT", async () => {
  const { calls, net } = upstream(() => json({ features: [{ properties: { GRAY_INDEX: 70 } }] }));
  // Kalifornien (Googles testtelefoner i Play) och Jakarta: ingen bild där.
  for (const q of ["lat=37.42&lon=-122.08", "lat=-6.21&lon=106.85"]) {
    const r = await call(`/v1/satellite?${q}`, { net, cache: memoryCache() });
    assert.equal(r.status, 200);
    assert.deepEqual(await r.json(), { time: null, temp: null, tempNorth: null });
  }
  assert.equal(calls.length, 0);
});

test("satCovers: Norden och Svalbard med, Amerika och Ostasien utanför", () => {
  assert.ok(satCovers(59.37, 16.51)); // Eskilstuna
  assert.ok(satCovers(71.17, 25.78)); // Nordkap
  assert.ok(satCovers(78.22, 15.65)); // Longyearbyen
  assert.ok(satCovers(64.15, -21.94)); // Reykjavik
  assert.ok(satCovers(40.42, -3.7)); // Madrid
  assert.ok(!satCovers(37.42, -122.08)); // Kalifornien
  assert.ok(!satCovers(41.88, -87.63)); // Chicago (New York syns på sned, ~78°)
  assert.ok(!satCovers(-6.21, 106.85)); // Jakarta
});

function text200(body) {
  return new Response(body, { status: 200, headers: { "Content-Type": "text/xml" } });
}

test("begränsningen per IP: 429 utan anrop utåt, nyckeln är IP-adressen", async () => {
  const keys = [];
  let allowed = false;
  const env = { API_LIMIT: { limit: async ({ key }) => (keys.push(key), { success: allowed }) } };
  const net = () => assert.fail("inget anrop utåt när gränsen är nådd");
  const stopped = await call("/v1/place?lat=59.37&lon=16.51", {
    env, net, cache: memoryCache(), headers: { "CF-Connecting-IP": "203.0.113.7" },
  });
  assert.equal(stopped.status, 429);
  assert.equal(stopped.headers.get("Retry-After"), "60");
  assert.deepEqual(keys, ["203.0.113.7"]);

  // Under gränsen går anropet igenom som vanligt (här fel position, 400).
  allowed = true;
  const through = await call("/v1/place", { env, net, cache: memoryCache() });
  assert.equal(through.status, 400);
});

test("utan API_LIMIT (lokalt och i testerna) släpps allt igenom", async () => {
  const r = await call("/v1/place", { env: {}, net: () => assert.fail(), cache: memoryCache() });
  assert.equal(r.status, 400);
});
