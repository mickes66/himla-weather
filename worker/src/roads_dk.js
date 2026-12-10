/**
 * Vägvädret i Danmark från Vejdirektoratets vägväderstationer (VejVejr,
 * mätta av DMI), via Dataudveksleren (licens CC BY 4.0: "Kilde:
 * Vejdirektoratet", med länk till vd.dk), i samma form som Trafikverkets
 * WeatherMeasurepoint, så att appen läser dem likadant (roads.dart).
 *
 * Till skillnad från Trafikverkets och Fintraffics stationer säger de
 * danska själva hur vägbanan är: torr, fuktig, våt, rimfrost, is, snö,
 * snömodd, svartis. Det skickas som Surface.State, med de svenska ord
 * appen redan översätter.
 *
 * Mätningarna (dataset 1104) är 2,5 MB XML för hela landet, utan ETag:
 * att tolka allt tar 4–9 ms, för nära Workerns 10 ms. Därför hämtas filen
 * högst var femte minut och hålls som text, och för varje station som
 * efterfrågas plockas bara dess block ut (indexOf). Stationernas lägen
 * ligger i data/vejvejr-stations.js (byggd av scripts/vejvejr_stations.py).
 * Vejdirektoratet får aldrig platsen: filen är densamma för alla.
 */

export const VD_CLIENT_ID = "facf8649-5654-4f29-9be1-d798ef9b61ef";
export const VD_TENANT = "f1044067-8c60-4022-98d8-69306c5f7238";
export const VD_TOKEN_URL = `https://login.microsoftonline.com/${VD_TENANT}/oauth2/v2.0/token`;
export const VD_MEASUREMENTS_URL = "https://distribution.dataudveksler.app.vd.dk/api/dataset/1104/latest/Xml";

/** Danmark med Bornholm och 30 km marginal (söder, norr, väster, öster). */
export const DK_BOX = [54.3, 58.0, 7.6, 15.6];

/** Formuläret för en token (OAuth 2, client credentials) med servicekontots lösenord. */
export function tokenBody(password) {
  return new URLSearchParams({
    client_id: VD_CLIENT_ID,
    scope: `${VD_CLIENT_ID}/.default`,
    client_secret: password,
    grant_type: "client_credentials",
  }).toString();
}

/**
 * Vägbanans tillstånd (DATEX II weatherRelatedRoadConditionType) som de
 * svenska ord appen översätter (roadPhrase), värst först. Torr, fuktig,
 * våt, vatten och "other" (givaren vet inte) säger inget om halka.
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

const SITE = "<ns5:siteMeasurements>";
const SITE_END = "</ns5:siteMeasurements>";

/** En stations block ur mätningarnas XML, eller null. */
export function stationBlock(xml, id) {
  const ref = xml.indexOf(`targetClass="roa:MeasurementSite" id="${id}"/>`);
  if (ref < 0) return null;
  const start = xml.lastIndexOf(SITE, ref);
  const end = xml.indexOf(SITE_END, ref);
  return start < 0 || end < 0 ? null : xml.slice(start, end);
}

/** Alla värden för [tag] i blocket: <tag>…<ns13:temperature>värde</…>. */
function temperatures(block, tag) {
  const out = [];
  let i = block.indexOf(tag);
  while (i >= 0) {
    const s = block.indexOf("<ns13:temperature>", i);
    if (s < 0) break;
    const v = parseFloat(block.slice(s + 18, block.indexOf("<", s + 18)));
    if (Number.isFinite(v)) out.push(v);
    i = block.indexOf(tag, s);
  }
  return out;
}

/** Alla texter i <tag>text</tag>. */
function texts(block, tag) {
  const out = [];
  const open = `<${tag}>`;
  let i = block.indexOf(open);
  while (i >= 0) {
    const s = i + open.length;
    out.push(block.slice(s, block.indexOf("<", s)));
    i = block.indexOf(open, s);
  }
  return out;
}

const round1 = (x) => Math.round(x * 10) / 10;

/**
 * En station som Trafikverkets WeatherMeasurepoint: luften, daggpunkten,
 * vägbanan (den kallaste givaren, där halkan börjar), nederbörden och
 * vägbanans tillstånd (Surface.State). null om blocket saknas eller är
 * gammalt.
 */
export function measurepoint([, name, lat, lon], block, now) {
  if (!block) return null;
  const time = Date.parse(texts(block, "ns5:timeValue")[0] ?? "");
  if (!Number.isFinite(time) || now - time > STALE_MS) return null;
  const air = temperatures(block, "<ns13:airTemperature>")[0];
  const dew = temperatures(block, "<ns13:dewPointTemperature>")[0];
  const surfaces = temperatures(block, "<ns13:roadSurfaceTemperature>");
  const surface = surfaces.length ? Math.min(...surfaces) : undefined;
  const fall = texts(block, "ns13:precipitationType")[0] ?? "";
  const state = worstState(texts(block, "ns5:weatherRelatedRoadConditionType"));
  const observation = {
    Weather: {
      Precipitation: /snow|sleet|hail|ice/i.test(fall)
        ? "snow"
        : !fall || /^(noPrecipitation|unknown|other)$/.test(fall)
          ? "no"
          : "rain",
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
