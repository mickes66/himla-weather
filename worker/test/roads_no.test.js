// Vägvädret i Norge (roads_no.js) mot riktiga mätningar från Statens
// vegvesen 2026-12-12 kl. 13.30 (norsk tid), åtta stationer utklippta.
// Testdatan i fixtures/no_measurements.xml: Statens vegvesen, NLOD.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";

import { VEGVESEN_STATIONS } from "../data/vegvesen-stations.js";
import { inBox } from "../src/roads_fi.js";
import { basicAuth, measurepoint, NO_BOX, stationBlock, worstState } from "../src/roads_no.js";

const xml = readFileSync(new URL("fixtures/no_measurements.xml", import.meta.url), "utf8");
const NOW = Date.parse("2026-12-12T12:40:00Z");
const station = (id) => VEGVESEN_STATIONS.find((s) => s[0] === id);
const point = (id) => measurepoint(station(id), stationBlock(xml, id), NOW);

test("stationslistan: id, namn och läge i Norge", () => {
  assert.ok(VEGVESEN_STATIONS.length > 400);
  assert.deepEqual(station("1829006"), ["1829006", "E6 Saltfjellet", 66.555, 15.323]);
  for (const [, name, lat, lon] of VEGVESEN_STATIONS) {
    assert.ok(name.length >= 3, name);
    assert.ok(!name.endsWith("IoT"), name);
    assert.ok(inBox(NO_BOX, lat, lon), name);
  }
});

test("en station utan tillstånd: luft, vägbana, ingen nederbörd", () => {
  assert.deepEqual(point("1629004"), {
    Name: "Fv 65 Bye",
    Geometry: { WGS84: "POINT (9.763 63.231)" },
    Observation: {
      Weather: { Precipitation: "no" },
      Air: { Temperature: { Value: -4.6 }, Dewpoint: { Value: -6.1 } },
      Surface: { Temperature: { Value: -3.5 } },
    },
  });
});

test("snö, is och snömodd på vägbanan: som appens svenska ord", () => {
  const snow = point("1829006");
  assert.equal(snow.Observation.Surface.State, "Snö");
  assert.equal(snow.Observation.Surface.Temperature.Value, -10.6);
  assert.deepEqual(snow.Observation.Air, { Temperature: { Value: -11.4 }, Dewpoint: { Value: -14.4 } });
  assert.equal(point("1829018").Observation.Surface.State, "Is");
  assert.equal(point("1429032").Observation.Surface.State, "Snömodd");
});

test("nederbörden: luften avgör snö eller regn, felvärdet 80,3 räknas inte", () => {
  // 0,1 mm/h i -7: snö.
  assert.equal(point("529024").Observation.Weather.Precipitation, "snow");
  // 0,1 mm/h i 0°: snö.
  assert.equal(point("1229015").Observation.Weather.Precipitation, "snow");
  // 80,3 mm/h i torrt väder: inget.
  assert.equal(point("629028").Observation.Weather.Precipitation, "no");
});

test("tillstånden: värst först, torrt och vått säger inget", () => {
  assert.equal(worstState(["dry", "slushOnRoad", "ice"]), "Is");
  assert.equal(worstState(["moist", "snow"]), "Snö");
  assert.equal(worstState(["dry", "moist", "wet", "other"]), null);
});

test("saknad station och gamla mätningar ger ingen station", () => {
  assert.equal(stationBlock(xml, "9999"), null);
  // Inte 1829006 när det frågas efter 182900.
  assert.equal(stationBlock(xml, "182900"), null);
  assert.equal(measurepoint(station("1629004"), null, NOW), null);
  // Folmo slutade skicka i september.
  assert.equal(point("229034"), null);
  assert.equal(measurepoint(station("1629004"), stationBlock(xml, "1629004"), NOW + 3 * 3600_000), null);
});

test("blocket är en stations, inte grannens", () => {
  const block = stationBlock(xml, "1829006");
  assert.ok(block.includes('id="1829006"'));
  assert.ok(!block.includes('id="1829018"'));
  assert.ok(!block.includes('id="1629004"'));
});

test("inloggningen: Basic med användare och lösenord", () => {
  assert.equal(basicAuth("anv", "lösen"), `Basic ${Buffer.from("anv:lösen").toString("base64")}`);
});

test("Norges ruta: Oslo, Tromsø och Kirkenes, inte Köpenhamn", () => {
  assert.ok(inBox(NO_BOX, 59.91, 10.75));
  assert.ok(inBox(NO_BOX, 69.65, 18.96));
  assert.ok(inBox(NO_BOX, 69.73, 30.05));
  assert.ok(!inBox(NO_BOX, 55.68, 12.57));
});
