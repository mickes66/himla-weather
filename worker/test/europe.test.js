// Övriga Europas varningar (europe.js, MeteoAlarm och DWD) med låtsade källor: node --test
import assert from "node:assert/strict";
import { test } from "node:test";
import { deflateRawSync } from "node:zlib";

import { forgetWarnings, handle } from "../src/handler.js";
import {
  addDwdEnglish,
  COUNTRIES,
  DWD_EN_URL,
  dwdStamp,
  dwdUrl,
  europeAreaName,
  europeAt,
  europeFeed,
  parseDwd,
  parseSwissAtom,
  parseSwissCap,
  unzip,
} from "../src/europe.js";
import { localize, METEOALARM_DISCLAIMER, parseMeteoAlarm, TYPE_NAMES } from "../src/warnings.js";

const NOW = Date.parse("2026-11-23T14:00:00Z");

const codes = (lat, lon) => Object.fromEntries([...europeAt(lat, lon)].map(([c, s]) => [c, [...s].sort()]));

test("europeAt: landet och områdena vid punkten, Norden och Tjeckien utanför", () => {
  assert.deepEqual(codes(48.86, 2.35), { fr: ["FR101"] }); // Paris (NUTS3 2013)
  assert.deepEqual(codes(53.35, -6.26), { ie: ["EI07", "IE012"] }); // Dublin: länet och dess FIPS-kod
  assert.deepEqual(codes(52.52, 13.4), { de: [] }); // Berlin: bara gränsen (DWD)
  assert.deepEqual(codes(47.37, 8.54), { ch: [] }); // Zürich
  assert.deepEqual(codes(51.51, -0.13), { uk: [] }); // London
  assert.deepEqual(codes(48.58, 7.75), { fr: ["FR421"] }); // Strasbourg, vid Rhen
  assert.deepEqual(codes(59.33, 18.07), {}); // Stockholm: SMHI
  assert.deepEqual(codes(60.17, 24.94), {}); // Helsingfors: FMI (warnings.js)
  assert.deepEqual(codes(50.08, 14.44), {}); // Prag: inte än
  assert.deepEqual(codes(56.5, 19.0), {}); // Östersjön
});

test("europeAt: strax utanför de förenklade ytorna tas närmaste område inom 2 km", () => {
  // Biarritz fyr (spetsen sticker ut i havet) och en punkt 10 km ut.
  assert.deepEqual(Object.keys(codes(43.495, -1.565)), ["fr"]);
  assert.deepEqual(codes(43.6, -1.75), {});
});

/** MeteoAlarms JSON: en varning med [areas] ([{desc, codes, polygon}]) på en-GB och [lang]. */
function alert({ id = "1", level = "2; yellow; Moderate", type = "1; Wind", areas, lang = "es-ES", expires = "2026-11-23T23:00:00+01:00", references, msgType = "Alert", sender = "Some Forecaster" }) {
  const info = (language) => ({
    language,
    event: language.startsWith("en") ? "Moderate wind warning" : "Aviso de vientos",
    headline: language.startsWith("en") ? "Yellow wind warning" : "Aviso amarillo",
    description: language.startsWith("en") ? "Gusts of 70 km/h." : "Rachas de 70 km/h.",
    instruction: language.startsWith("en") ? "Be aware." : "Esté atento.",
    onset: "2026-11-23T12:00:00+01:00",
    expires,
    senderName: sender,
    parameter: [
      { valueName: "awareness_level", value: level },
      { valueName: "awareness_type", value: type },
    ],
    area: areas.map((a) => ({
      areaDesc: a.desc,
      ...(a.codes ? { geocode: a.codes.map((value) => ({ valueName: "EMMA_ID", value })) } : {}),
      ...(a.polygon ? { polygon: [a.polygon] } : {}),
    })),
  });
  return {
    alert: {
      identifier: `id-${id}`,
      status: "Actual",
      msgType,
      sent: "2026-11-23T11:20:00+01:00",
      ...(references ? { references } : {}),
      info: [info(lang), info("en-GB")],
    },
  };
}

/** En ruta runt (lat, lon) som MeteoAlarm skriver ytor: "lat,lon lat,lon …". */
const box = (lat, lon, d = 0.5) =>
  [[lat - d, lon - d], [lat - d, lon + d], [lat + d, lon + d], [lat + d, lon - d], [lat - d, lon - d]].map(([a, b]) => `${a},${b}`).join(" ");

test("parseMeteoAlarm för Europa: kända koder, källans namn, flödets områdesnamn, bara engelska", () => {
  const known = new Set(["ES219", "ES220"]);
  const list = parseMeteoAlarm(
    { warnings: [alert({ areas: [{ desc: "Cordillera Cantábrica de León", codes: ["ES219"] }, { desc: "Okänd", codes: ["XX999"] }] })] },
    { country: "es", known: (c) => known.has(c), source: "AEMET", tz: "Europe/Madrid", langs: ["en"], now: NOW },
  );
  assert.equal(list.length, 1);
  const w = list[0];
  assert.deepEqual(w.codes, ["ES219"]);
  assert.deepEqual(w.names, { ES219: "Cordillera Cantábrica de León" });
  assert.equal(w.source, "AEMET");
  assert.equal(w.tz, "Europe/Madrid");
  assert.equal(w.type, "wind");
  assert.deepEqual(Object.keys(w.event), ["en-GB"]);
  assert.match(w.id, /^es-1-/);
});

test("parseMeteoAlarm för Europa: grönt, utgånget, avlyst och ersatt bort", () => {
  const known = () => true;
  const feed = {
    warnings: [
      alert({ id: "green", level: "1; green; Minor", areas: [{ desc: "A", codes: ["A1"] }] }),
      alert({ id: "old", expires: "2026-11-18T06:58:07+01:00", areas: [{ desc: "A", codes: ["A1"] }] }),
      alert({ id: "cancel", msgType: "Cancel", areas: [{ desc: "A", codes: ["A1"] }] }),
      // Ukraina: den gamla och uppdateringen som pekar på den.
      alert({ id: "v1", areas: [{ desc: "B", codes: ["B1"] }] }),
      alert({ id: "v2", references: "sender,id-v1,2026-11-23T10:00:00+02:00", areas: [{ desc: "B", codes: ["B1"] }] }),
    ],
  };
  const list = parseMeteoAlarm(feed, { country: "ua", known, now: NOW });
  assert.equal(list.length, 1);
  assert.equal(list[0].issued, "2026-11-23T11:20:00+01:00");
  // Utan källans namn i COUNTRIES: senderName.
  assert.equal(list[0].source, "Some Forecaster");
});

test("parseMeteoAlarm: havet bara för kustvarningar, både koderna och ytornas namn", () => {
  const sea = new Set(["EI822"]);
  const opts = { country: "ie", known: () => true, sea: (c) => sea.has(c), now: NOW };
  // Irlands stormvarning för sjöfarten: bara havets kod → bort.
  assert.equal(parseMeteoAlarm({ warnings: [alert({ areas: [{ desc: "Bloody Foreland to Belfast Lough", codes: ["EI822"] }] })] }, opts).length, 0);
  // Kustvarningen (7) på samma kod gäller.
  assert.equal(parseMeteoAlarm({ warnings: [alert({ type: "7; coastalevent", areas: [{ desc: "Coast", codes: ["EI822"] }] })] }, opts).length, 1);
  // Estland: ytor utan koder, havet på namnet; länet blir kvar.
  const ee = parseMeteoAlarm(
    {
      warnings: [
        alert({ id: "sea", lang: "et-EE", areas: [{ desc: "Western Gulf of Finland", polygon: box(59.4, 24.5) }] }),
        alert({ id: "lake", lang: "et-EE", areas: [{ desc: "Lake Peipus", polygon: box(58.5, 27.4) }] }),
        alert({ id: "land", lang: "et-EE", areas: [{ desc: "Tartu county", polygon: box(58.4, 26.7) }] }),
      ],
    },
    { country: "ee", known: () => false, now: NOW },
  );
  assert.deepEqual(ee.map((w) => w.area["en-GB"]), ["Tartu county"]);
  assert.ok(ee[0].polygons.length && ee[0].bbox);
});

test("localize i Europa: platsens område ur flödet, källan och MeteoAlarms krav sist", () => {
  const known = new Set(["ES219"]);
  const list = parseMeteoAlarm(
    { warnings: [alert({ areas: [{ desc: "Cordillera Cantábrica de León", codes: ["ES219"] }] })] },
    { country: "es", known: (c) => known.has(c), source: "AEMET", tz: "Europe/Madrid", langs: ["en"], now: NOW },
  );
  const [w] = localize(list, 42.7, -5.9, NOW, "sv", "en-GB", new Set(["ES219"]), europeAreaName("es"));
  assert.equal(w.event, TYPE_NAMES.wind.sv);
  assert.equal(w.area, "Cordillera Cantábrica de León");
  assert.equal(w.source, "AEMET");
  const note = w.sections.find((s) => s.code === "SOURCE").text;
  assert.match(note, /^Yellow wind warning\nUtfärdad 23 nov\. 11:20 \(AEMET, www\.meteoalarm\.org\)\n/);
  assert.ok(note.endsWith(METEOALARM_DISCLAIMER));
  assert.equal(localize(list, 42.7, -5.9, NOW, "sv", "en-GB", new Set(["ES220"]), europeAreaName("es")).length, 0);
});

test("alla länder har tidszon, och de med flöde ett namn hos MeteoAlarm", () => {
  for (const [c, v] of Object.entries(COUNTRIES)) {
    assert.ok(v.tz, c);
    assert.ok(c === "de" || v.slug, c);
    assert.doesNotThrow(() => new Intl.DateTimeFormat("sv-SE", { timeZone: v.tz }), c);
  }
});

const DWD = {
  features: [
    { properties: { AREADESC: "Weitendorf", WARNCELLID: 113076101, IDENTIFIER: "2.49.0.0.276.0.DWD.PVW.1795924380000.0f1e.DEU", SENT: "2026-11-23T12:33:00Z", STATUS: "Actual", MSGTYPE: "Alert", EVENT: "LEICHTER SCHNEEFALL", SEVERITY: "Minor", EC_GROUP: "SNOWFALL", EC_II: "70", ONSET: "2026-11-23T16:00:00Z", EXPIRES: "2026-11-24T01:00:00Z", HEADLINE: "Amtliche WARNUNG vor LEICHTEM SCHNEEFALL", DESCRIPTION: "1 bis 5 cm.", INSTRUCTION: "Vorsicht." } },
    // Samma varning en gång till (två kommunytor): räknas en gång.
    { properties: { AREADESC: "Weitendorf", IDENTIFIER: "2.49.0.0.276.0.DWD.PVW.1795924380000.0f1e.DEU", STATUS: "Actual", MSGTYPE: "Alert", SEVERITY: "Minor", EC_GROUP: "SNOWFALL", EXPIRES: "2026-11-24T01:00:00Z" } },
    { properties: { AREADESC: "Weitendorf", IDENTIFIER: "b", STATUS: "Actual", MSGTYPE: "Alert", EVENT: "ORKANARTIGE BÖEN", SEVERITY: "Severe", EC_GROUP: "WIND", EXPIRES: "2026-11-24T01:00:00Z" } },
    { properties: { AREADESC: "Weitendorf", IDENTIFIER: "c", STATUS: "Actual", MSGTYPE: "Alert", EVENT: "UV-INDEX", SEVERITY: "Moderate", EC_GROUP: "UV", EXPIRES: "2026-11-24T01:00:00Z" } },
    { properties: { AREADESC: "Weitendorf", IDENTIFIER: "d", STATUS: "Actual", MSGTYPE: "Cancel", SEVERITY: "Minor", EC_GROUP: "FROST", EXPIRES: "2026-11-24T01:00:00Z" } },
    { properties: { AREADESC: "Weitendorf", IDENTIFIER: "e", STATUS: "Actual", MSGTYPE: "Alert", SEVERITY: "Minor", EC_GROUP: "FROST", EXPIRES: "2026-11-23T08:00:00Z" } },
  ],
};

test("parseDwd: DWD:s nivåer som hos MeteoAlarm, typen, en per varning, avlyst och utgånget bort", () => {
  const list = parseDwd(DWD, NOW);
  assert.deepEqual(list.map((w) => [w.level, w.type, w.event["de-DE"]]), [
    [1, "snowfall", "Leichter Schneefall"],
    [3, "wind", "Orkanartige Böen"],
    [2, null, "UV-Index"],
  ]);
  const [w] = localize(list, 53.71, 11.74, NOW, "sv", "de-DE", new Set());
  assert.equal(w.event, "Snöfall");
  assert.equal(w.area, "Weitendorf");
  const note = w.sections.at(-1).text;
  assert.equal(note, "Amtliche WARNUNG vor LEICHTEM SCHNEEFALL\nUtfärdad 23 nov. 13:33 (Deutscher Wetterdienst, www.dwd.de)");
  assert.match(dwdUrl(53.71, 11.74), /CQL_FILTER=CONTAINS%28THE_GEOM%2CPOINT%2853\.71\+11\.74%29%29/);
});

/** En CAP-fil som i DWD:s engelska arkiv (förkortad). */
function dwdCap({ cell = "113076101", ii = "70", onset = "2026-11-23T17:00:00+01:00", headline = "Official WARNING of LIGHT SNOWFALL" } = {}) {
  return `<?xml version="1.0" encoding="UTF-8"?>
<alert xmlns="urn:oasis:names:tc:emergency:cap:1.2">
  <info>
    <language>en</language>
    <event>light snowfall</event>
    <eventCode>
      <valueName>II</valueName>
      <value>${ii}</value>
    </eventCode>
    <onset>${onset}</onset>
    <headline>${headline}</headline>
    <description>There is a risk of light snowfall (level 1 of 4).
Snow: &gt; 1 cm</description>
    <instruction>Be careful.</instruction>
    <area>
      <areaDesc>Gemeinde Weitendorf</areaDesc>
      <geocode>
        <valueName>WARNCELLID</valueName>
        <value>${cell}</value>
      </geocode>
    </area>
  </info>
</alert>`;
}

/** Ett zip-arkiv som DWD:s: [namn, text], deflate. */
function zipOf(files) {
  const parts = [], dir = [];
  let at = 0;
  for (const [name, text] of files) {
    const n = Buffer.from(name), raw = Buffer.from(text), data = deflateRawSync(raw);
    const local = Buffer.alloc(30);
    local.writeUInt32LE(0x04034b50, 0);
    local.writeUInt16LE(8, 8);
    local.writeUInt32LE(data.length, 18);
    local.writeUInt32LE(raw.length, 22);
    local.writeUInt16LE(n.length, 26);
    const central = Buffer.alloc(46);
    central.writeUInt32LE(0x02014b50, 0);
    central.writeUInt16LE(8, 10);
    central.writeUInt32LE(data.length, 20);
    central.writeUInt32LE(raw.length, 24);
    central.writeUInt16LE(n.length, 28);
    central.writeUInt32LE(at, 42);
    parts.push(local, n, data);
    dir.push(central, n);
    at += 30 + n.length + data.length;
  }
  const size = dir.reduce((a, b) => a + b.length, 0);
  const end = Buffer.alloc(22);
  end.writeUInt32LE(0x06054b50, 0);
  end.writeUInt16LE(files.length, 8);
  end.writeUInt16LE(files.length, 10);
  end.writeUInt32LE(size, 12);
  end.writeUInt32LE(at, 16);
  return Buffer.concat([...parts, ...dir, end]);
}

test("dwdStamp: tidsstämpeln i id:t och i CAP-filens namn", () => {
  assert.equal(dwdStamp("2.49.0.0.276.0.DWD.PVW.1796038320000.5d42.DEU"), "1796038320000");
  assert.equal(dwdStamp("2.49.0.0.276.0.DWD.PVW.1796038320000.bc91.ENG.xml"), "1796038320000");
  assert.equal(dwdStamp("x"), null);
});

test("unzip: DWD:s arkiv, deflate", async () => {
  const files = await unzip(zipOf([["a.xml", "hej å"], ["b.xml", dwdCap()]]));
  assert.equal(files[0], "hej å");
  assert.match(files[1], /LIGHT SNOWFALL/);
  await assert.rejects(unzip(Buffer.from("inget zip här, bara text som är lång nog")));
});

test("addDwdEnglish: samma kommun, händelse och start; annars tyskan", () => {
  const list = parseDwd(DWD, NOW);
  const [w] = addDwdEnglish(list, [dwdCap({ cell: "999" }), dwdCap()]);
  assert.equal(w.event["en-GB"], "Light snowfall");
  assert.equal(w.area["en-GB"], "Gemeinde Weitendorf");
  assert.equal(w.headline["en-GB"], "Official WARNING of LIGHT SNOWFALL");
  assert.deepEqual(w.sections, [
    ["HAPPENS", { "de-DE": "1 bis 5 cm.", "en-GB": "There is a risk of light snowfall (level 1 of 4).\nSnow: > 1 cm" }],
    ["ADVICE", { "de-DE": "Vorsicht.", "en-GB": "Be careful." }],
  ]);
  // Annan händelse eller annan start: inte samma varning.
  for (const other of [dwdCap({ ii: "71" }), dwdCap({ onset: "2026-11-23T18:00:00+01:00" })]) {
    const [kept] = addDwdEnglish(list, [other]);
    assert.equal(kept.headline["en-GB"], undefined);
    assert.equal(localize([kept], 0, 0, NOW, "en", "en-GB")[0].sections[0].text, "1 bis 5 cm.");
  }
  // Varningar utan kommun eller händelse (två av tre här) lämnas som de är.
  assert.equal(addDwdEnglish(list, [dwdCap()])[1], list[1]);
});

/** Schweiz Atom-flöde: en post per varning, ytan runt (lat, lon). */
function swissEntry({ title = "Orange Snow-ice Warning issued for Switzerland - Erstfeld-Engelberg", lat = 46.85, lon = 8.57, uuid = "u1", expires = "2026-11-24T07:00:00+00:00", status = "Actual" } = {}) {
  return `<entry>
    <cap:polygon>${box(lat, lon, 0.1)}</cap:polygon>
    <cap:areaDesc>Erstfeld-Engelberg</cap:areaDesc>
    <cap:event>Danger of road icing</cap:event>
    <cap:sent>2026-11-21T10:00:00+00:00</cap:sent>
    <cap:expires>${expires}</cap:expires>
    <cap:onset>2026-11-21T12:00:00+00:00</cap:onset>
    <cap:severity>Severe</cap:severity>
    <cap:message_type>Alert</cap:message_type>
    <cap:status>${status}</cap:status>
    <link type="application/cap+xml" href="https://feeds.meteoalarm.org/api/v1/warnings/feeds-switzerland/${uuid}"/>
    <title>${title}</title>
  </entry>`;
}

const swissFeed = (...entries) => `<?xml version="1.0"?><feed>${entries.join("")}</feed>`;

const SWISS_CAP = `<alert><info><language>de</language><description>- Mögliche Auswirkungen: Rutschgefahr.</description></info>
<info><language>en</language><event>Danger of road icing</event><headline>Danger of road icing</headline>
<description>- Possible impacts: Risk of skidding.
- Recommendations for action: Stay informed.
- Type of the danger: danger of slippery roads due to snow crust, above 600 m a.s.l.</description>
<instruction>Stay informed.</instruction></info></alert>`;

test("parseSwissCap: etiketter med texten på nästa rad, punkter utan etikett", () => {
  const cap = `<alert><info><language>en</language><headline>Heavy snowfall</headline><description>- Possible impacts: Disruption to road, rail and air travel.
- Warning valid above 1600 m a.s.l.
- Fresh snow:
Above 1600 m a.s.l. 50-70 cm
- Snowfall line:
1700-700 m (sinking)
-
Accompanied by winds at gale force</description><instruction>Stay informed.</instruction></info></alert>`;
  assert.deepEqual(parseSwissCap(cap).sections, [
    ["HAPPENS", { en: "Warning valid above 1600 m a.s.l.\nFresh snow: Above 1600 m a.s.l. 50-70 cm\nSnowfall line: 1700-700 m (sinking)\nAccompanied by winds at gale force" }],
    ["AFFECT", { en: "Disruption to road, rail and air travel." }],
    ["ADVICE", { en: "Stay informed." }],
  ]);
});

test("parseSwissAtom och parseSwissCap: nivån ur titeln, typen, ytan; texten i tre rubriker", () => {
  const list = parseSwissAtom(swissFeed(swissEntry(), swissEntry({ uuid: "old", expires: "2026-11-23T07:00:00+00:00" })), NOW);
  assert.equal(list.length, 1);
  assert.equal(list[0].level, 2);
  assert.equal(list[0].type, "snowIce");
  assert.equal(list[0].cap, "https://feeds.meteoalarm.org/api/v1/warnings/feeds-switzerland/u1");
  assert.deepEqual(parseSwissCap(SWISS_CAP), {
    headline: { en: "Danger of road icing" },
    sections: [
      ["HAPPENS", { en: "Danger of slippery roads due to snow crust, above 600 m a.s.l." }],
      ["AFFECT", { en: "Risk of skidding." }],
      ["ADVICE", { en: "Stay informed." }],
    ],
  });
});

function memoryCache() {
  const items = new Map();
  return {
    async match(key) {
      const item = items.get(key.url);
      return item ? new Response(item) : undefined;
    },
    async put(key, response) {
      items.set(key.url, await response.text());
    },
  };
}

async function get(path, net, cache) {
  const waits = [];
  const response = await handle(
    new Request(`https://api.himlaweather.com${path}`),
    {},
    { waitUntil: (p) => waits.push(p) },
    { fetch: net, cache },
  );
  await Promise.all(waits);
  return response;
}

/** Låtsade källor: Frankrikes flöde, DWD, Schweiz Atom och CAP. */
function sources() {
  const calls = [];
  const france = {
    warnings: [
      {
        alert: {
          identifier: "fr-1",
          status: "Actual",
          msgType: "Alert",
          sent: "2026-11-23T06:00:00+01:00",
          info: ["fr-FR", "en-GB"].map((language) => ({
            language,
            event: "Moderate wind warning",
            headline: "Yellow wind warning",
            senderName: "METEO-FRANCE",
            onset: "2026-11-23T12:00:00+01:00",
            expires: "2026-11-24T06:00:00+01:00",
            parameter: [
              { valueName: "awareness_level", value: "2; yellow; Moderate" },
              { valueName: "awareness_type", value: "1; Wind" },
            ],
            area: [{ areaDesc: "Paris", geocode: [{ valueName: "NUTS3", value: "FR101" }] }],
          })),
        },
      },
    ],
  };
  const net = async (url) => {
    calls.push(url);
    if (url.includes("feeds-france")) return Response.json(france);
    if (url.includes("maps.dwd.de")) return Response.json(DWD);
    if (url === DWD_EN_URL) {
      return new Response(
        zipOf([
          ["2.49.0.0.276.0.DWD.PVW.1795924380000.9a8b.ENG.xml", dwdCap()],
          // Annan tidsstämpel: packas inte upp (kunde lika gärna vara trasig).
          ["2.49.0.0.276.0.DWD.PVW.1795900000000.77aa.ENG.xml", dwdCap({ headline: "Fel varning" })],
        ]),
        { headers: { "Last-Modified": "Mon, 23 Nov 2026 13:30:00 GMT" } },
      );
    }
    if (url.includes("legacy-atom-switzerland")) return new Response(swissFeed(swissEntry(), swissEntry({ lat: 46.0, lon: 7.0, uuid: "far" })));
    if (url.includes("feeds-switzerland/")) return new Response(SWISS_CAP);
    return new Response("", { status: 500 });
  };
  return { calls, net };
}

test("/v1/warnings i Frankrike: flödet var 4:e minut, samma bytes tolkas inte om", async (t) => {
  forgetWarnings();
  t.mock.timers.enable({ apis: ["Date"], now: NOW });
  const { calls, net } = sources();
  const cache = memoryCache();
  let r = await get("/v1/warnings?lat=48.86&lon=2.35&lang=en", net, cache);
  const [w] = (await r.json()).warnings;
  assert.equal(w.source, "Météo-France");
  assert.equal(w.event, "Strong wind");
  assert.equal(w.area, "Paris");
  assert.deepEqual(calls, ["https://feeds.meteoalarm.org/api/v1/warnings/feeds-france"]);
  // Inom 4 minuter: ur minnet.
  t.mock.timers.setTime(NOW + 3 * 60_000);
  await get("/v1/warnings?lat=48.86&lon=2.35&lang=sv", net, cache);
  assert.equal(calls.length, 1);
  // Efter 4: frågas igen; samma svar, samma lista.
  t.mock.timers.setTime(NOW + 5 * 60_000);
  r = await get("/v1/warnings?lat=48.86&lon=2.35&lang=sv", net, cache);
  assert.equal(calls.length, 2);
  assert.equal((await r.json()).warnings[0].event, "Kraftig vind");
});

test("/v1/warnings i Tyskland: DWD per ruta, engelsk text, sparat i fem minuter", async (t) => {
  forgetWarnings();
  t.mock.timers.enable({ apis: ["Date"], now: NOW });
  const { calls, net } = sources();
  const cache = memoryCache();
  const r = await get("/v1/warnings?lat=53.71&lon=11.74&lang=sv", net, cache);
  const ws = (await r.json()).warnings;
  assert.deepEqual(ws.map((w) => w.event), ["Snöfall", "Kraftig vind", "UV-Index"]);
  // Texten på engelska ur CAP-arkivet, rubrikerna på appens språk.
  assert.equal(ws[0].sections[0].title, "Vad händer?");
  assert.equal(ws[0].sections[0].text, "There is a risk of light snowfall (level 1 of 4).\nSnow: > 1 cm");
  assert.match(ws[0].sections.at(-1).text, /^Official WARNING of LIGHT SNOWFALL\n/);
  // Utan engelsk motsvarighet: tyskan.
  assert.equal(ws[1].event, "Kraftig vind");
  assert.deepEqual(calls.map((u) => u.slice(0, 30)), ["https://maps.dwd.de/geoserver/", DWD_EN_URL.slice(0, 30)]);
  await get("/v1/warnings?lat=53.71&lon=11.74&lang=en", net, cache);
  assert.equal(calls.length, 2);
  // En annan ruta inom fem minuter: WFS:en igen, arkivet ur minnet.
  await get("/v1/warnings?lat=53.8&lon=11.9&lang=en", net, cache);
  assert.equal(calls.length, 3);
});

test("/v1/warnings i Schweiz: texten bara för varningarna vid punkten, sparad", async (t) => {
  forgetWarnings();
  t.mock.timers.enable({ apis: ["Date"], now: NOW });
  const { calls, net } = sources();
  const cache = memoryCache();
  let r = await get("/v1/warnings?lat=46.85&lon=8.57&lang=sv", net, cache);
  const [w] = (await r.json()).warnings;
  assert.equal(w.level, "orange");
  assert.equal(w.event, "Snö och halka");
  assert.equal(w.source, "MeteoSwiss");
  assert.deepEqual(w.sections.map((s) => s.code), ["HAPPENS", "AFFECT", "ADVICE", "SOURCE"]);
  assert.deepEqual(calls.map((u) => u.split("/").pop()), ["meteoalarm-legacy-atom-switzerland", "u1"]);
  // En annan instans av Workern: texten ur cachen.
  forgetWarnings();
  r = await get("/v1/warnings?lat=46.85&lon=8.57&lang=en", net, cache);
  assert.equal((await r.json()).warnings[0].sections[0].text, "Danger of slippery roads due to snow crust, above 600 m a.s.l.");
  assert.equal(calls.filter((u) => u.endsWith("/u1")).length, 1);
});

test("europeFeed: MeteoAlarms adress per land, Schweiz Atom", () => {
  assert.equal(europeFeed("mk", NOW).url, "https://feeds.meteoalarm.org/api/v1/warnings/feeds-republic-of-north-macedonia");
  assert.equal(europeFeed("ch", NOW).url, "https://feeds.meteoalarm.org/feeds/meteoalarm-legacy-atom-switzerland");
});
