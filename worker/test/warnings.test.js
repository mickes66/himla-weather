// Varningarna (warnings.js) och /v1/warnings med låtsade källor: node --test
import assert from "node:assert/strict";
import { test } from "node:test";

import { forgetWarnings, handle } from "../src/handler.js";
import {
  dkAreasAt,
  fmiRing,
  insideAny,
  localize,
  packList,
  METEOALARM_DISCLAIMER,
  parseFmiWarnings,
  parseMeteoAlarm,
  parseMet,
  sourceLang,
  TYPE_NAMES,
  unpackList,
  SECTION_TITLES,
  LANGS,
} from "../src/warnings.js";

/** En ruta runt (lat, lon) i FMI:s ordning: "lat,lon lat,lon …". */
const fmiBox = (lat, lon) =>
  [[lat - 1, lon - 1], [lat - 1, lon + 1], [lat + 1, lon + 1], [lat + 1, lon - 1], [lat - 1, lon - 1]]
    .map(([a, b]) => `${a},${b}`)
    .join(" ");

function fmiInfo(lang, { code = "wind", color = "yellow", headline, event, description, impacts, polygon }) {
  return `<info>
    <language>${lang}</language>
    <event>${event}</event>
    <eventCode><valueName>profile:cap:https://alerts.fmi.fi/cap/profile/v1.1.0</valueName><value>${code}</value></eventCode>
    <onset>2026-11-09T14:44:05+02:00</onset>
    <expires>2026-11-09T23:00:00+02:00</expires>
    <headline>${headline}</headline>
    <description>${description}</description>
    <parameter><valueName>color</valueName><value>${color}</value></parameter>
    <parameter><valueName>typicalImpacts</valueName><value>${impacts}</value></parameter>
    <area><areaDesc>Utsjoki</areaDesc><polygon>${polygon}</polygon></area>
  </info>`;
}

function fmiEntry(id, opts = {}) {
  const polygon = fmiBox(69.9, 27.0);
  return `<entry><content type="text/xml"><alert xmlns="urn:oasis:names:tc:emergency:cap:1.2">
    <identifier>urn:oid:2.49.0.1.246.0.0.2026.27002645.${id}</identifier>
    <status>${opts.status ?? "Actual"}</status>
    <msgType>${opts.msgType ?? "Update"}</msgType>
    ${fmiInfo("fi-FI", {
      ...opts,
      event: "Tuulivaroitus maa-alueille",
      headline: "Keltainen tuulivaroitus maa-alueille: Pohjois-Lappi, ma 14.44 - 23.00",
      description: "Tuulivaroitus maa-alueille: Länsituuli on voimakasta, puuskissa 20 m/s.",
      impacts: "Yksittäisiä kaatuneita puita.",
      polygon,
    })}
    ${fmiInfo("sv-FI", {
      ...opts,
      event: "Vindvarning för landområden",
      headline: "Gul vindvarning för landområden: Norra Lappland, mån 14.44 - 23.00",
      description: "Vindvarning för landområden: Västlig vind, i byarna 20 m/s &amp; mer.",
      impacts: "Enstaka träd faller.",
      polygon,
    })}
    ${fmiInfo("en-GB", {
      ...opts,
      event: "Wind warning for land areas",
      headline: "Yellow wind warning for land areas: Northern Lapland, Mon 14.44 - 23.00",
      description: "Wind warning for land areas: Westerly wind, gusts 20 m/s.",
      impacts: "Single fallen trees.",
      polygon,
    })}
  </alert></content></entry>`;
}

const fmiFeed = (...entries) => `<?xml version="1.0"?><feed>${entries.join("")}</feed>`;

/** MET:s GeoJSON med en varning över Finnmark (ruta runt 70.2, 23.5). */
function metFeed({ lang = "en", level = "2; yellow; Moderate", type = "Update", area } = {}) {
  const [la, lo] = [70.2, 23.5];
  return {
    type: "FeatureCollection",
    features: [
      {
        type: "Feature",
        geometry: {
          type: "Polygon",
          coordinates: [[[lo - 1, la - 1], [lo + 1, la - 1], [lo + 1, la + 1], [lo - 1, la + 1], [lo - 1, la - 1]]],
        },
        properties: {
          id: `2.49.0.1.578.0.${Math.random()}`,
          status: "Actual",
          type,
          geographicDomain: "land",
          awareness_level: level,
          event: "wind",
          eventAwarenessName: lang === "no" ? "Kraftige vindkast" : "Strong wind gusts",
          area: area ?? (lang === "no" ? "Deler av Finnmark og Troms" : "Parts of Finnmark and Troms"),
          county: ["56", "55"],
          description: lang === "no" ? "Lokalt kraftige vindkast." : "Locally strong wind gusts.",
          consequences: "Loose objects can be blown away.",
          instruction: "Secure loose objects.",
        },
        when: { interval: ["2026-11-09T08:00:00+00:00", "2026-11-09T23:00:00+00:00"] },
      },
    ],
  };
}

const NOW = Date.parse("2026-11-09T15:00:00Z");

/** MeteoAlarms JSON för Danmark: en varning på da-DK och en-GB över [codes]. */
function dkAlert({ codes = ["DK008", "DK818"], level = "2; yellow; Moderate", type = "1; Wind", status = "Actual", msgType = "Alert", id = "1" } = {}) {
  const info = (language, event, headline, description) => ({
    area: [{ areaDesc: language === "da-DK" ? "Hovedstaden" : "Capital region", geocode: codes.map((value) => ({ value, valueName: "EMMA_ID" })) }],
    event,
    headline,
    description,
    instruction: language === "da-DK" ? "Fastgør løse genstande." : "Secure loose objects.",
    language,
    onset: "2026-11-09T14:00:00+01:00",
    expires: "2026-11-09T23:59:00+01:00",
    parameter: [
      { value: level, valueName: "awareness_level" },
      { value: type, valueName: "awareness_type" },
    ],
    senderName: "Danmarks Meteorologiske Institut",
  });
  return {
    alert: {
      identifier: `2.49.0.1.208.0.${id}`,
      msgType,
      status,
      sent: "2026-11-09T13:05:00+01:00",
      info: [
        info("da-DK", "Moderate Kraftig vind", "Varsel om kraftig vind for Hovedstaden", "Kraftige vindstød op til 25 m/s."),
        info("en-GB", "Moderate Strong wind", "Warning of strong wind for the Capital region", "Strong gusts up to 25 m/s."),
      ],
    },
  };
}

const dkFeed = (...alerts) => ({ warnings: alerts });

test("MeteoAlarm: nivån, typen, koderna och DMI:s namn utan allvaret först; grönt och avlyst bort", () => {
  const list = parseMeteoAlarm(
    dkFeed(
      dkAlert(),
      dkAlert({ level: "1; green; Minor", id: "2" }),
      dkAlert({ msgType: "Cancel", id: "3" }),
      dkAlert({ status: "Test", id: "4" }),
      dkAlert({ codes: ["XX001"], id: "5" }),
    ),
  );
  assert.equal(list.length, 1);
  const [w] = list;
  assert.equal(w.source, "DMI");
  assert.equal(w.level, 1);
  assert.equal(w.type, "wind");
  assert.deepEqual(w.codes, ["DK008", "DK818"]);
  assert.deepEqual(w.event, { "da-DK": "Kraftig vind", "en-GB": "Strong wind" });
  assert.equal(w.issued, "2026-11-09T13:05:00+01:00");
  assert.equal(w.sections[0][1]["da-DK"], "Kraftige vindstød op til 25 m/s.");
  // Samma id när DMI uppdaterar varningen (nytt identifier).
  assert.equal(parseMeteoAlarm(dkFeed(dkAlert({ id: "9" })))[0].id, w.id);
});

test("dkAreasAt: kuststäder och gränsorter får sitt landområde, grannländerna inget", () => {
  const at = (lat, lon) => [...dkAreasAt(lat, lon)].sort();
  assert.deepEqual(at(55.676, 12.568), ["DK008"]); // København
  assert.deepEqual(at(55.1, 14.706), ["DK003", "DK820"]); // Rønne: kusten och Bornholm (0,3 km)
  assert.deepEqual(at(56.036, 12.613), ["DK008", "DK818"]); // Helsingør
  assert.deepEqual(at(54.826, 9.36), ["DK005"]); // Padborg, 1,4 km utanför
  assert.deepEqual(at(54.79, 9.43), []); // Flensburg
  assert.deepEqual(at(56.046, 12.694), []); // Helsingborg
  assert.deepEqual(at(55.605, 13.0), []); // Malmö
});

test("Danmark: översatt typ, platsens område, DMI:s original och MeteoAlarms krav sist", () => {
  const all = parseMeteoAlarm(dkFeed(dkAlert()));
  const kbh = dkAreasAt(55.676, 12.568);
  const [da] = localize(all, 55.676, 12.568, NOW, "da", sourceLang("dk", "da"), kbh);
  assert.equal(da.event, "Kraftig vind");
  assert.equal(da.area, "København og Nordsjælland");
  assert.equal(da.source, "DMI");
  assert.equal(da.sections[0].text, "Kraftige vindstød op til 25 m/s.");
  const note = da.sections.at(-1);
  assert.equal(note.code, "SOURCE");
  assert.equal(note.title, "Om varslet");
  const [headline, issued, disclaimer] = note.text.split("\n");
  assert.equal(headline, "Varsel om kraftig vind for Hovedstaden");
  assert.match(issued, /^Udsendt 9\. nov\.?,? 13[.:]05 \(DMI, www\.meteoalarm\.org\)$/);
  assert.equal(disclaimer, METEOALARM_DISCLAIMER);
  // Svenska: typen på svenska, DMI:s engelska text och rubrik under.
  const [sv] = localize(all, 55.676, 12.568, NOW, "sv", sourceLang("dk", "sv"), kbh);
  assert.equal(sv.event, "Kraftig vind");
  assert.equal(sv.sections[0].text, "Strong gusts up to 25 m/s.");
  assert.match(sv.sections.at(-1).text, /^Warning of strong wind for the Capital region\nUtfärdad 9 nov\.? 13[.:]05/);
  // Odense: utanför varningens områden.
  assert.deepEqual(localize(all, 55.396, 10.388, NOW, "da", "da-DK", dkAreasAt(55.396, 10.388)), []);
});

test("FMI: rätt språk, området ur rubriken, händelsen bort ur texten, havet bort", () => {
  const xml = fmiFeed(
    fmiEntry("111"),
    fmiEntry("222", { code: "seaWind" }),
    fmiEntry("333", { msgType: "Cancel" }),
    fmiEntry("444", { color: "green" }),
    fmiEntry("555", { status: "Test" }),
  );
  const [w, ...rest] = parseFmiWarnings(xml);
  assert.equal(rest.length, 0);
  assert.equal(w.id, "fi-111");
  assert.equal(w.source, "FMI");
  assert.equal(w.level, 1);
  assert.equal(w.type, "wind");
  // Alla tre språken ur samma flöde.
  assert.deepEqual(w.area, { "fi-FI": "Pohjois-Lappi", "sv-FI": "Norra Lappland", "en-GB": "Northern Lapland" });
  assert.deepEqual(w.sections[0], [
    "HAPPENS",
    {
      "fi-FI": "Länsituuli on voimakasta, puuskissa 20 m/s.",
      "sv-FI": "Västlig vind, i byarna 20 m/s & mer.",
      "en-GB": "Westerly wind, gusts 20 m/s.",
    },
  ]);
  assert.equal(w.sections[1][1]["sv-FI"], "Enstaka träd faller.");
  assert.equal(w.sections.length, 2); // ingen ADVICE i flödet
  // Ytan med [lon, lat].
  assert.deepEqual(w.polygons[0][0][0], [26, 68.9]);
  assert.deepEqual(w.bbox, [68.9, 70.9, 26, 28]);
});

test("fmiRing: lat,lon blir [lon, lat] med fyra decimaler", () => {
  assert.deepEqual(fmiRing(" 69.849196,28.32992 69.659409,28.078273\n 70,-1.5 "), [
    [28.3299, 69.8492],
    [28.0783, 69.6594],
    [-1.5, 70],
  ]);
});

test("MET: nivån, ytan och ett id som håller när MET uppdaterar", () => {
  const [a] = parseMet(metFeed(), "en");
  const [b] = parseMet(metFeed(), "en");
  assert.equal(a.level, 1);
  assert.equal(a.type, "wind");
  assert.equal(a.id, b.id);
  // Samma varning på norska: samma id (fylkena, inte områdets namn).
  assert.equal(parseMet(metFeed({ lang: "no" }), "no")[0].id, a.id);
  assert.deepEqual(a.area, { en: "Parts of Finnmark and Troms" });
  assert.match(a.id, /^no-wind-/);
  assert.deepEqual(a.sections.map(([c]) => c), ["HAPPENS", "AFFECT", "ADVICE"]);
  assert.equal(parseMet(metFeed({ type: "Cancel" })).length, 0);
  assert.equal(parseMet(metFeed({ level: "3; orange; Severe" }))[0].level, 2);
  assert.equal(parseMet(metFeed({ level: "4; red; Extreme" }))[0].level, 3);
});

test("källans språk: eget när det finns, annars engelska", () => {
  assert.equal(sourceLang("no", "nb"), "no");
  assert.equal(sourceLang("no", "sv"), "en");
  assert.equal(sourceLang("no", "fi"), "en");
  assert.equal(sourceLang("fi", "fi"), "fi-FI");
  assert.equal(sourceLang("fi", "sv"), "sv-FI");
  assert.equal(sourceLang("fi", "nb"), "en-GB");
  // Spanska (2.0.5): ingen nordisk källa har spanska, så engelska.
  assert.equal(sourceLang("no", "es"), "en");
  assert.equal(sourceLang("fi", "es"), "en-GB");
  assert.equal(sourceLang("dk", "es"), "en-GB");
});

test("localize: punkten, utgångna och rubriken på appens språk", () => {
  const met = parseMet(metFeed(), "en");
  // Finsk användare i Norge: finsk rubrik, MET:s engelska text.
  const [fi] = localize(met, 70.2, 23.5, NOW, "fi", "en");
  assert.equal(fi.event, "Kova tuuli");
  assert.equal(fi.level, "yellow");
  assert.equal(fi.start, "2026-11-09T08:00:00.000Z");
  assert.equal(fi.end, "2026-11-09T23:00:00.000Z");
  assert.equal(fi.sections[0].title, "Mitä tapahtuu?");
  assert.equal(fi.sections[0].text, "Locally strong wind gusts.");
  // Spansk användare: spansk rubrik, MET:s engelska text.
  const [es] = localize(met, 70.2, 23.5, NOW, "es", "en");
  assert.equal(es.event, "Viento fuerte");
  assert.equal(es.sections[0].title, "¿Qué está pasando?");
  assert.equal(es.sections[0].text, "Locally strong wind gusts.");
  // Norsk användare: MET:s egna norska namn.
  const [nb] = localize(parseMet(metFeed({ lang: "no" }), "no"), 70.2, 23.5, NOW, "nb", "no");
  assert.equal(nb.event, "Kraftige vindkast");
  assert.equal(nb.area, "Deler av Finnmark og Troms");
  // Utanför ytan, och efter att den gått ut.
  assert.equal(localize(met, 60, 10, NOW, "sv", "en").length, 0);
  assert.equal(localize(met, 70.2, 23.5, Date.parse("2026-11-10T00:00:00Z"), "sv", "en").length, 0);
  // FMI: alltid typen översatt, också på källans eget språk.
  const fmi = parseFmiWarnings(fmiFeed(fmiEntry("1")));
  const [sv] = localize(fmi, 69.9, 27, NOW, "sv", "sv-FI");
  assert.equal(sv.event, "Kraftig vind");
  assert.equal(sv.area, "Norra Lappland");
  assert.equal(sv.start, "2026-11-09T12:44:05.000Z"); // FMI:s +02:00 som UTC
  assert.equal(sv.sections[0].text, "Västlig vind, i byarna 20 m/s & mer.");
  // Samma lista på finska och (för en norrman) engelska.
  assert.equal(localize(fmi, 69.9, 27, NOW, "fi", "fi-FI")[0].area, "Pohjois-Lappi");
  assert.equal(localize(fmi, 69.9, 27, NOW, "nb", "en-GB")[0].area, "Northern Lapland");
  assert.equal(localize(fmi, 69.9, 27, NOW, "nb", "en-GB")[0].event, "Kraftig vind");
});

test("packList: varje ring en gång i cachen, unpackList ger samma lista med delade ringar", () => {
  const a = [[24, 60], [25, 60], [25, 61], [24, 60]];
  const b = [[26, 62], [27, 62], [27, 63], [26, 62]];
  const list = [
    { id: "fi-1", polygons: [[a], [b]] },
    { id: "fi-2", polygons: [[a]] },
    { id: "dk-1", codes: ["DK001"] },
  ];
  const packed = JSON.parse(JSON.stringify(packList(list)));
  assert.equal(packed.rings.length, 2);
  assert.deepEqual(packed.list[1].polygons, [[0]]);
  const back = unpackList(packed);
  assert.deepEqual(back, list);
  assert.equal(back[0].polygons[0][0], back[1].polygons[0][0]); // samma ring, inte en kopia
});

test("insideAny: ytor vars ruta punkten inte ligger i hoppas över, hål räknas", () => {
  const square = (s, w) => [[w, s], [w + 1, s], [w + 1, s + 1], [w, s + 1], [w, s]];
  const polygons = [[square(60, 24)], [square(62, 26)]];
  assert.equal(insideAny(polygons, 60.5, 24.5), true);
  assert.equal(insideAny(polygons, 62.2, 26.2), true);
  assert.equal(insideAny(polygons, 61, 25.5), false); // mellan ytorna, inuti varningens ruta
  // Hålet (62,4–63, 26,4–27) i den andra ytan.
  const holed = [[square(62, 26), [[26.4, 62.4], [26.8, 62.4], [26.8, 62.8], [26.4, 62.8], [26.4, 62.4]]]];
  assert.equal(insideAny(holed, 62.6, 26.6), false);
  assert.equal(insideAny(holed, 62.2, 26.2), true);
});

test("alla typer och rubriker finns på alla språk", () => {
  for (const table of [TYPE_NAMES, SECTION_TITLES]) {
    for (const [key, names] of Object.entries(table)) {
      for (const lang of LANGS) assert.ok(names[lang], `${key} saknar ${lang}`);
    }
  }
});

/** Cache i minnet (som i handler.test.js). */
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

/** Låtsade källor: MET efter språket, FMI ett flöde; [status] styr svaret. */
function sources() {
  const calls = [];
  let status = 200;
  const net = async (url, init = {}) => {
    calls.push({ url, headers: init.headers ?? {} });
    if (status !== 200) return new Response(status === 304 ? null : "", { status });
    if (url.includes("meteoalarm.org")) return Response.json(dkFeed(dkAlert()));
    if (url.includes("api.met.no")) {
      return Response.json(metFeed({ lang: new URL(url).searchParams.get("lang") }), {
        headers: { "Last-Modified": "Mon, 09 Nov 2026 14:30:43 GMT" },
      });
    }
    return new Response(fmiFeed(fmiEntry("9")), { headers: { ETag: '"fmi-1"' } });
  };
  return { calls, net, set: (s) => (status = s) };
}

test("/v1/warnings: bara länderna vars ruta punkten ligger i, ett FMI-flöde för alla språk", async (t) => {
  forgetWarnings();
  t.mock.timers.enable({ apis: ["Date"], now: NOW });
  const { calls, net } = sources();
  const cache = memoryCache();
  // Kalmar: utanför alla rutor och områden (SMHI frågar appen själv).
  let r = await get("/v1/warnings?lat=56.66&lon=16.36&lang=sv", net, cache);
  assert.deepEqual(await r.json(), { warnings: [] });
  assert.equal(calls.length, 0);
  // Finnmark: i både Norges och Finlands ruta; MET:s yta träffar.
  r = await get("/v1/warnings?lat=70.2&lon=23.5&lang=fi", net, cache);
  const { warnings } = await r.json();
  assert.deepEqual(calls.map((c) => new URL(c.url).host).sort(), ["alerts.fmi.fi", "api.met.no"]);
  assert.match(calls.find((c) => c.url.includes("met.no")).url, /lang=en&geographicDomain=land/);
  assert.match(calls.find((c) => c.url.includes("fmi.fi")).url, /atom_en-GB\.xml$/);
  assert.equal(warnings.length, 1);
  assert.equal(warnings[0].source, "MET Norway");
  // Köpenhamn: MeteoAlarms danska flöde.
  r = await get("/v1/warnings?lat=55.68&lon=12.57&lang=da", net, cache);
  const dk = (await r.json()).warnings;
  assert.equal(dk.length, 1);
  assert.equal(dk[0].source, "DMI");
  assert.equal(calls.length, 3);
  assert.match(calls[2].url, /feeds-denmark$/);
  // Malmö: i Danmarks ruta men i inget danskt område → tomt.
  r = await get("/v1/warnings?lat=55.6&lon=13.0&lang=sv", net, cache);
  assert.deepEqual(await r.json(), { warnings: [] });
  // Lappland på svenska och finska: samma FMI-flöde, inga nya anrop.
  r = await get("/v1/warnings?lat=69.9&lon=27.0&lang=sv", net, cache);
  assert.equal((await r.json()).warnings[0].area, "Norra Lappland");
  r = await get("/v1/warnings?lat=69.9&lon=27.0&lang=fi", net, cache);
  assert.equal((await r.json()).warnings[0].area, "Pohjois-Lappi");
  assert.equal(calls.length, 3);
  // Ur cachen när minnet är tömt (en annan instans av Workern).
  forgetWarnings();
  await get("/v1/warnings?lat=69.9&lon=27.0&lang=sv", net, cache);
  assert.equal(calls.length, 3);
});

test("/v1/warnings: Danmark frågas var 4:e minut (MeteoAlarms krav), inte var 15:e", async (t) => {
  forgetWarnings();
  t.mock.timers.enable({ apis: ["Date"], now: NOW });
  const { calls, net } = sources();
  const cache = memoryCache();
  await get("/v1/warnings?lat=55.68&lon=12.57&lang=da", net, cache);
  t.mock.timers.tick(3 * 60_000);
  await get("/v1/warnings?lat=55.68&lon=12.57&lang=da", net, cache);
  assert.equal(calls.length, 1);
  t.mock.timers.tick(2 * 60_000);
  await get("/v1/warnings?lat=55.68&lon=12.57&lang=da", net, cache);
  assert.equal(calls.length, 2);
});

test("/v1/warnings: efter 15 minuter frågas källan med ETag; 304 tolkas inte om", async (t) => {
  forgetWarnings();
  t.mock.timers.enable({ apis: ["Date"], now: NOW });
  const { calls: all, net, set } = sources();
  // Punkten ligger i båda ländernas rutor; här räknas FMI:s anrop.
  const calls = { get length() { return all.filter((c) => c.url.includes("fmi.fi")).length; } };
  const fmi = () => all.filter((c) => c.url.includes("fmi.fi"));
  const cache = memoryCache();
  await get("/v1/warnings?lat=69.9&lon=27.0&lang=sv", net, cache);
  assert.equal(calls.length, 1);
  t.mock.timers.tick(14 * 60_000);
  await get("/v1/warnings?lat=69.9&lon=27.0&lang=sv", net, cache);
  assert.equal(calls.length, 1);
  t.mock.timers.tick(2 * 60_000);
  set(304);
  const r = await get("/v1/warnings?lat=69.9&lon=27.0&lang=sv", net, cache);
  assert.equal(calls.length, 2);
  assert.equal(fmi()[1].headers["If-None-Match"], '"fmi-1"');
  assert.equal((await r.json()).warnings[0].area, "Norra Lappland");
  // 304 räknas som kollat: inga nya frågor på 15 minuter.
  await get("/v1/warnings?lat=69.9&lon=27.0&lang=sv", net, cache);
  assert.equal(calls.length, 2);
});

test("/v1/warnings: källan nere ger den sparade listan; utan sparad 502; 400 utan position", async (t) => {
  forgetWarnings();
  t.mock.timers.enable({ apis: ["Date"], now: NOW });
  const { net, set } = sources();
  const cache = memoryCache();
  await get("/v1/warnings?lat=69.9&lon=27.0&lang=sv", net, cache);
  t.mock.timers.tick(20 * 60_000);
  set(500);
  let r = await get("/v1/warnings?lat=69.9&lon=27.0&lang=sv", net, cache);
  assert.equal(r.status, 200);
  assert.equal((await r.json()).warnings.length, 1);
  forgetWarnings();
  r = await get("/v1/warnings?lat=64.5&lon=27.5&lang=xx", net, memoryCache());
  assert.equal(r.status, 502);
  assert.equal((await get("/v1/warnings?lang=sv", net, memoryCache())).status, 400);
});
