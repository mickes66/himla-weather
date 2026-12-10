// Vägvädret i Danmark (roads_dk.js) mot riktiga mätningar från
// Vejdirektoratet 2026-12-10 kl. 19.50 (dansk tid), fem stationer utklippta.
// Testdatan i fixtures/dk_measurements.xml: Vejdirektoratet, CC BY 4.0.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";

import { VEJVEJR_STATIONS } from "../data/vejvejr-stations.js";
import { inBox } from "../src/roads_fi.js";
import { DK_BOX, measurepoint, stationBlock, tokenBody, VD_CLIENT_ID, worstState } from "../src/roads_dk.js";

const xml = readFileSync(new URL("fixtures/dk_measurements.xml", import.meta.url), "utf8");
const NOW = Date.parse("2026-12-10T19:00:00Z");
const station = (id) => VEJVEJR_STATIONS.find((s) => s[0] === id);

test("stationslistan: id, namn och läge, utan Kastrups banor", () => {
  assert.ok(VEJVEJR_STATIONS.length > 400);
  assert.deepEqual(station("1001"), ["1001", "Hundested", 55.958, 11.921]);
  assert.equal(station("1810"), undefined); // banan "30" på Kastrup
  for (const [, name, lat, lon] of VEJVEJR_STATIONS) {
    assert.ok(name.length >= 3, name);
    assert.ok(inBox(DK_BOX, lat, lon), name);
  }
});

test("ett blocks mätningar: torr väg med luft, daggpunkt och kallaste givaren", () => {
  const p = measurepoint(station("1001"), stationBlock(xml, "1001"), NOW);
  assert.deepEqual(p, {
    Name: "Hundested",
    Geometry: { WGS84: "POINT (11.921 55.958)" },
    Observation: {
      Weather: { Precipitation: "no" },
      Air: { Temperature: { Value: 2 }, Dewpoint: { Value: -3.3 } },
      // Två givare i vägbanan, −0,1° och +0,1°: den kallaste gäller.
      Surface: { Temperature: { Value: -0.1 } },
    },
  });
});

test("is och rimfrost på vägbanan: det värsta, som appens svenska ord", () => {
  const p = measurepoint(station("4005"), stationBlock(xml, "4005"), NOW);
  assert.equal(p.Observation.Surface.State, "Is");
  assert.equal(p.Observation.Surface.Temperature.Value, -1.4);
  // Stationen mäter bara vägbanan: ingen luft.
  assert.equal(p.Observation.Air, undefined);
});

test("snöfall och regn", () => {
  assert.equal(measurepoint(station("2304"), stationBlock(xml, "2304"), NOW).Observation.Weather.Precipitation, "snow");
  assert.equal(measurepoint(station("2010"), stationBlock(xml, "2010"), NOW).Observation.Weather.Precipitation, "rain");
});

test("tillstånden: värst först, torrt och vått säger inget", () => {
  assert.equal(worstState(["dry", "rime", "ice"]), "Is");
  assert.equal(worstState(["blackIce"]), "Is");
  assert.equal(worstState(["moist", "slushOnRoad"]), "Snömodd");
  assert.equal(worstState(["icyPatches", "snow"]), "Fläckvis is");
  assert.equal(worstState(["dry", "moist", "wet", "surfaceWater", "other"]), null);
});

test("saknad station och gamla mätningar ger ingen station", () => {
  assert.equal(stationBlock(xml, "9999"), null);
  assert.equal(measurepoint(station("1001"), null, NOW), null);
  const later = NOW + 3 * 3600_000;
  assert.equal(measurepoint(station("1001"), stationBlock(xml, "1001"), later), null);
});

test("token: servicekontots id och lösenord, client credentials", () => {
  const body = new URLSearchParams(tokenBody("hemligt"));
  assert.equal(body.get("client_id"), VD_CLIENT_ID);
  assert.equal(body.get("scope"), `${VD_CLIENT_ID}/.default`);
  assert.equal(body.get("client_secret"), "hemligt");
  assert.equal(body.get("grant_type"), "client_credentials");
});

test("Danmarks ruta: Köpenhamn och Bornholm, inte Berlin", () => {
  assert.ok(inBox(DK_BOX, 55.68, 12.57));
  assert.ok(inBox(DK_BOX, 55.1, 14.9));
  assert.ok(!inBox(DK_BOX, 52.52, 13.4));
});
