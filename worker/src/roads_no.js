/**
 * Vägvädret i Norge från Statens vegvesens vägväderstationer, via DATEX
 * II v3.1 (Norsk lisens for offentlige data, NLOD: källan Statens
 * vegvesen ska alltid anges), i samma form som Trafikverkets
 * WeatherMeasurepoint, så att appen läser dem likadant (roads.dart).
 *
 * Som de danska stationerna säger en del av de norska (ungefär var sjätte)
 * själva hur vägbanan är: snö, is, snömodd. Det skickas som
 * Surface.State, med de svenska ord appen redan översätter.
 *
 * Mätningarna är 2,2 MB XML för hela landet (GetMeasuredWeatherData), som
 * i Danmark: filen hämtas högst var femte minut och hålls som text, och för
 * varje station som efterfrågas plockas bara dess block ut (indexOf).
 * Stationernas lägen ligger i data/vegvesen-stations.js (byggd av
 * scripts/vegvesen_stations.py). Statens vegvesen får aldrig platsen:
 * filen är densamma för alla.
 */

export const NPRA_MEASUREMENTS_URL =
  "https://datex-server-get-v3-1.atlas.vegvesen.no/datexapi/GetMeasuredWeatherData/pullsnapshotdata";

/** Norge med 30 km marginal (söder, norr, väster, öster). */
export const NO_BOX = [57.7, 71.5, 4.2, 31.6];

/** Basic-inloggningen för DATEX-kontot. */
export function basicAuth(user, password) {
  const bytes = new TextEncoder().encode(`${user}:${password}`);
  return `Basic ${btoa(String.fromCharCode(...bytes))}`;
}

/**
 * Vägbanans tillstånd (DATEX II weatherRelatedRoadConditionType) som de
 * svenska ord appen översätter (roadPhrase), värst först. Torr, fuktig,
 * våt och "other" säger inget om halka.
 */
const STATES = [
  [["blackIce", "ice", "iceBuildUp", "iceSheets", "wetAndIcyRoad", "wetIcyPavement", "freezingOfWetRoads", "freezingPavements", "freezingRain"], "Is"],
  [["icyPatches"], "Fläckvis is"],
  [["snow", "deepSnow", "freshSnow", "looseSnow", "packedSnow", "snowOnTheRoad", "snowOnPavement", "snowDrifts"], "Snö"],
  [["slushOnRoad", "slushStrings"], "Snömodd"],
  [["rime"], "Rimfrost"],
];

/** Det värsta tillståndet bland vägbanans givare, eller null. */
export function worstState(types) {
  for (const [names, word] of STATES) {
    if (types.some((t) => names.includes(t))) return word;
  }
  return null;
}

/** Mätningar äldre än så räknas inte (en station som slutat skicka). */
export const STALE_MS = 2 * 3600_000;

/**
 * Över så här många mm/h är det inte nederbörd utan ett felvärde: några
 * stationer skickar 80,3 i torrt väder (2026-12-12).
 */
const MAX_RAIN = 50;

/** En stations block ur mätningarnas XML, eller null. */
export function stationBlock(xml, id) {
  const ref = xml.indexOf(`targetClass="roa:MeasurementSite" id="${id}"`);
  if (ref < 0) return null;
  const start = xml.lastIndexOf("siteMeasurements>", ref);
  const end = xml.indexOf("siteMeasurements>", ref);
  return start < 0 || end < 0 ? null : xml.slice(start, end);
}

/** Alla tal i <…tag><…inner>tal</…> (prefixen kan vara vilka som helst). */
function values(block, tag, inner) {
  const re = new RegExp(`<(?:\\w+:)?${tag}>\\s*<(?:\\w+:)?${inner}>([^<]+)<`, "g");
  return [...block.matchAll(re)].map((m) => parseFloat(m[1])).filter(Number.isFinite);
}

/** Alla texter i <…tag>text</…>. */
function texts(block, tag) {
  return [...block.matchAll(new RegExp(`<(?:\\w+:)?${tag}>([^<]*)<`, "g"))].map((m) => m[1]);
}

const round1 = (x) => Math.round(x * 10) / 10;

/**
 * En station som Trafikverkets WeatherMeasurepoint: luften, daggpunkten,
 * vägbanan (den kallaste givaren), nederbörden och vägbanans tillstånd
 * (Surface.State). Stationerna säger inte vad som faller, bara hur mycket:
 * luftens temperatur får avgöra, som för regnradarn. null om blocket
 * saknas eller är gammalt.
 */
export function measurepoint([, name, lat, lon], block, now) {
  if (!block) return null;
  const at = block.match(/<(?:\w+:)?measurementTimeDefault>\s*<(?:\w+:)?timeValue>([^<]+)</);
  const time = Date.parse(at?.[1] ?? "");
  if (!Number.isFinite(time) || now - time > STALE_MS) return null;
  const air = values(block, "airTemperature", "temperature")[0];
  const dew = values(block, "dewPointTemperature", "temperature")[0];
  const surfaces = values(block, "roadSurfaceTemperature", "temperature");
  const surface = surfaces.length ? Math.min(...surfaces) : undefined;
  const rain = values(block, "precipitationIntensity", "millimetresPerHourIntensity").filter((x) => x <= MAX_RAIN)[0];
  const state = worstState(texts(block, "weatherRelatedRoadConditionType"));
  const observation = {
    Weather: {
      Precipitation: !(rain >= 0.1) ? "no" : air !== undefined && air <= 0.5 ? "snow" : "rain",
    },
  };
  if (air !== undefined || dew !== undefined) {
    observation.Air = {
      ...(air !== undefined ? { Temperature: { Value: round1(air) } } : {}),
      ...(dew !== undefined ? { Dewpoint: { Value: round1(dew) } } : {}),
    };
  }
  if (surface !== undefined || state) {
    observation.Surface = {
      ...(surface !== undefined ? { Temperature: { Value: round1(surface) } } : {}),
      ...(state ? { State: state } : {}),
    };
  }
  return {
    Name: name,
    Geometry: { WGS84: `POINT (${lon} ${lat})` },
    Observation: observation,
  };
}
