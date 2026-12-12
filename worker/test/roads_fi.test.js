// Väglaget i Finland (roads_fi.js) mot riktiga svar från Digitraffic
// 2026-12-10 kl. 16 (snöfall i Nyland), utklippta kring Helsingfors.
// Testdatan i fixtures/fi_*.json: Fintraffic / digitraffic.fi, CC BY 4.0.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";

import {
  inBox,
  FI_BOX,
  kmToLine,
  measurepoint,
  nearSections,
  nearStations,
  nearSweden,
  parseForecasts,
  parseSections,
  parseStations,
  SE_BOX,
  stationName,
} from "../src/roads_fi.js";

const fixture = (name) => JSON.parse(readFileSync(new URL(`fixtures/${name}`, import.meta.url)));
const HELSINKI = [60.17, 24.94];

test("sträckorna: bara finska vägar, namnet delat i väg och plats", () => {
  const sections = parseSections(fixture("fi_sections.json"));
  // 33 i utklippet, varav en i Ryssland (Viipuri - Primorsk) som hoppas över.
  assert.equal(sections.length, 32);
  const vt1 = sections.find((s) => s.id === "00001_001_000_0");
  assert.equal(vt1.road, "Vt 1");
  assert.equal(vt1.place, "Helsinki - Kehä III");
  assert.deepEqual(vt1.line[0], [60.167, 24.944]);
  assert.ok(!sections.some((s) => s.place.includes("Viipuri")));
});

test("prognoserna: bara väglag som inte är normalt, just nu (0h)", () => {
  const c = parseForecasts(fixture("fi_forecasts.json"));
  assert.deepEqual(c["00001_001_000_0"], [3, "SNOW"]);
  // Normalt väglag finns inte med (som Trafikverkets ConditionCode > 1).
  const all = fixture("fi_forecasts.json").forecastSections;
  const normal = all.filter((s) => s.forecasts[0].overallRoadCondition === "NORMAL_CONDITION");
  assert.ok(normal.length > 0);
  for (const s of normal) assert.equal(c[s.id], undefined);
});

test("stationerna: inga flygplatsbanor, tunnlar, test- eller extragivare", () => {
  const stations = parseStations(fixture("fi_stations.json"));
  const names = stations.map((s) => s[1]);
  assert.ok(names.includes("Espoo Nupuri"));
  assert.ok(names.includes("Helsinki Lapinlahti")); // "kt51_Hki_Lapinlahti"
  assert.ok(!names.some((n) => /LA04|tunneli|Opt|IoT/i.test(n)));
  assert.equal(stationName("vt1_Espoo_Nupuri"), "Espoo Nupuri");
  assert.equal(stationName("Kt81_Rovaniemi_Juotasniemi"), "Rovaniemi Juotasniemi");
  assert.equal(stationName("Åland_Eckerö"), "Åland Eckerö");
});

test("avståndet till en sträcka är till närmaste punkten på linjen, inte hörnen", () => {
  // En rak linje 60.0–60.4 längs 25.0: från 60.2/25.1 är det ~5,6 km
  // rakt österut, fast båda hörnen ligger över 20 km bort.
  const line = [[60.0, 25.0], [60.4, 25.0]];
  const d = kmToLine(line, 60.2, 25.1);
  assert.ok(d > 5 && d < 6, `${d}`);
});

test("nära Helsingfors: sträckorna inom 30 km som Trafikverkets RoadCondition", () => {
  const sections = parseSections(fixture("fi_sections.json"));
  const c = parseForecasts(fixture("fi_forecasts.json"));
  const near = nearSections(sections, c, ...HELSINKI);
  assert.ok(near.length > 0);
  const vt1 = near.find((s) => s.LocationText === "Helsinki - Kehä III");
  assert.deepEqual(vt1, {
    RoadNumber: "Vt 1",
    LocationText: "Helsinki - Kehä III",
    ConditionCode: 3,
    ConditionText: "Mycket besvärligt",
    Cause: "Snö",
  });
  // Vt 4 vid Tervola (Lappland) är långt borta.
  assert.ok(!near.some((s) => s.LocationText.includes("Tervola")));
});

test("de tre närmaste stationerna inom 25 km, närmast först", () => {
  const stations = parseStations(fixture("fi_stations.json"));
  const near = nearStations(stations, ...HELSINKI);
  assert.equal(near.length, 3);
  assert.equal(near[0][1], "Helsinki Lapinlahti");
  assert.ok(near[0][4] <= near[1][4] && near[1][4] <= near[2][4]);
  // Långt ute i havet: ingen station inom 25 km.
  assert.deepEqual(nearStations(stations, 59.5, 24.9), []);
});

test("en stations mätningar som WeatherMeasurepoint", () => {
  const now = Date.parse("2026-12-10T15:30:00Z");
  const p = measurepoint([1001, "Espoo Nupuri", 60.228, 24.596], fixture("fi_station_1001.json"), now);
  assert.deepEqual(p, {
    Name: "Espoo Nupuri",
    Geometry: { WGS84: "POINT (24.596 60.228)" },
    Observation: {
      // SADE 5: måttlig snö eller snöblandat.
      Weather: { Precipitation: "snow" },
      Air: { Temperature: { Value: -2.3 }, Dewpoint: { Value: -2.3 } },
      Surface: { Temperature: { Value: -1.2 } },
    },
  });
});

test("gamla mätningar räknas inte, och regn är regn", () => {
  const data = (value, at) => ({
    sensorValues: [
      { name: "ILMA", value: 3.1, measuredTime: at },
      { name: "SADE", value, measuredTime: at },
    ],
  });
  const now = Date.parse("2026-12-10T15:30:00Z");
  const station = [1, "X", 60, 25];
  assert.equal(measurepoint(station, data(2, "2026-12-10T15:29:00Z"), now).Observation.Weather.Precipitation, "rain");
  assert.equal(measurepoint(station, data(0, "2026-12-10T15:29:00Z"), now).Observation.Weather.Precipitation, "no");
  // Tre timmar gammal: givaren har slutat skicka, varken luft eller nederbörd.
  const old = measurepoint(station, data(5, "2026-12-10T12:29:00Z"), now);
  assert.equal(old.Observation.Air, undefined);
  assert.equal(old.Observation.Weather.Precipitation, "no");
});

test("länderna: Haparanda och Torneå i båda, Helsingfors bara i Finland, Eskilstuna bara i Sverige", () => {
  assert.ok(inBox(FI_BOX, 65.84, 24.15) && inBox(SE_BOX, 65.84, 24.15));
  assert.ok(inBox(FI_BOX, ...HELSINKI) && !inBox(SE_BOX, ...HELSINKI));
  assert.ok(inBox(SE_BOX, 59.37, 16.51) && !inBox(FI_BOX, 59.37, 16.51));
  // Mariehamn (Åland) hör till Finland.
  assert.ok(inBox(FI_BOX, 60.1, 19.94));
  // Trafikverket: Köpenhamn (Malmö inom 30 km), Göteborg och Strömstad,
  // men inte Hundested eller Skagen.
  assert.ok(nearSweden(55.68, 12.57) && nearSweden(57.71, 11.97) && nearSweden(58.94, 11.17));
  assert.ok(!nearSweden(55.96, 11.92) && !nearSweden(57.72, 10.58));
});
