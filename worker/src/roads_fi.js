/**
 * Väglaget i Finland från Fintraffics Digitraffic (tie.digitraffic.fi,
 * licens CC BY 4.0: "Källa: Fintraffic / digitraffic.fi"), i samma form
 * som Trafikverkets svar, så att appen läser båda likadant (roads.dart).
 *
 *  - Sträckorna: Fintraffics 277 "enkla" prognossträckor (t.ex. "Vt 1:
 *    Helsinki - Kehä III") med väglaget just nu (prognosen "0h", som är en
 *    observation): normalt, dåligt eller mycket dåligt, och vägbanan (snö,
 *    is, delvis isig, snömodd, rimfrost …). Dåligt blir Trafikverkets kod 2
 *    och mycket dåligt kod 3, med svenska texter som appen redan översätter.
 *  - Stationerna: vägväderstationerna med luftens och vägbanans temperatur,
 *    daggpunkt och nederbörd, de tre närmaste inom 25 km.
 *
 * Fintraffic får aldrig platsen: sträckorna, prognoserna och stationslistan
 * hämtas för hela landet och väljs ut här, och de närmaste stationernas
 * mätningar hämtas per station (id), delade av alla i närheten.
 */

export const DIGITRAFFIC = "https://tie.digitraffic.fi";
export const SECTIONS_URL = `${DIGITRAFFIC}/api/weather/v2/forecast-sections-simple`;
export const FORECASTS_URL = `${DIGITRAFFIC}/api/weather/v2/forecast-sections-simple/forecasts`;
export const STATIONS_URL = `${DIGITRAFFIC}/api/weather/v2/stations`;
export const stationUrl = (id) => `${DIGITRAFFIC}/api/weather/v2/stations/${id}/data`;

/** Digitraffic vill veta vilken app som frågar (ingen e-post eller annat). */
export const DIGITRAFFIC_HEADERS = { "Digitraffic-User": "HimlaVader", "Accept-Encoding": "gzip" };

/** Finland med 30 km marginal (söder, norr, väster, öster), Åland medräknat. */
export const FI_BOX = [59.4, 70.4, 19.0, 31.9];

/** Sverige med 30 km marginal: bara där har Trafikverket något att säga. */
export const SE_BOX = [55.0, 69.4, 10.5, 24.7];

export const inBox = ([s, n, w, e], lat, lon) => lat >= s && lat <= n && lon >= w && lon <= e;

/**
 * Nära svenska vägar (30 km): rutan, men inte Själland och Jylland, som
 * rutan annars täcker. Väster om 12° bara norr om 57,3° (Göteborg och
 * Bohuslän); så kommer Köpenhamn med (Malmö) men inte Hundested eller Skagen.
 */
export const nearSweden = (lat, lon) =>
  inBox(SE_BOX, lat, lon) && (lon >= 12.0 || (lat >= 57.3 && lon >= 10.8));

/** Vägbanan (roadCondition) som Trafikverkets orsak, på svenska som appen översätter. */
export const CAUSES = {
  SNOW: "Snö",
  ICE: "Is",
  PARTLY_ICY: "Fläckvis is",
  SLUSH: "Snömodd",
  FROST: "Rimfrost",
};

/** Fintraffics helhetsbedömning som Trafikverkets kod och text. */
export const CONDITIONS = {
  POOR_CONDITION: [2, "Besvärligt"],
  EXTREMELY_POOR_CONDITION: [3, "Mycket besvärligt"],
};

/** Väglag inom 30 km och stationer inom 25 km, som Trafikverkets frågor. */
export const SECTION_KM = 30;
export const STATION_KM = 25;

/** Bara finska vägar ("Vt 1: …"); Fintraffic har också några sträckor i Ryssland. */
const ROAD = /^((?:Vt|Kt|St|Mt|Yt) \d+): (.+)$/;

/**
 * Sträckornas läge, en gång om dagen: [{id, road, place, line}], där line
 * är [lat, lon]-par med tre decimaler (~100 m räcker för 30 km).
 */
export function parseSections(json) {
  const out = [];
  for (const f of json.features ?? []) {
    const m = ROAD.exec(f.properties?.description ?? "");
    const coords = f.geometry?.type === "LineString" ? f.geometry.coordinates : null;
    if (!m || !coords?.length) continue;
    out.push({
      id: f.properties.id ?? f.id,
      road: m[1],
      place: m[2],
      line: coords.map(([lon, lat]) => [round3(lat), round3(lon)]),
    });
  }
  return out;
}

const round3 = (x) => Math.round(x * 1000) / 1000;

/**
 * Väglaget just nu per sträcka: {id: [kod, vägbanan]} för de sträckor där
 * det inte är normalt (som Trafikverkets fråga, ConditionCode > 1).
 */
export function parseForecasts(json) {
  const out = {};
  for (const s of json.forecastSections ?? []) {
    const now = (s.forecasts ?? []).find((f) => f.forecastName === "0h");
    const c = CONDITIONS[now?.overallRoadCondition];
    if (c) out[s.id] = [c[0], now.roadCondition ?? ""];
  }
  return out;
}

/**
 * Vägväderstationerna som samlar data: [[id, namn, lat, lon]]. Inte
 * flygplatsernas banor (Hki_Vantaa_LA04…, EFOU_…), teststationerna eller
 * tunnlarna (vägbanan är varm där inne och säger inget om halkan ute), och
 * inte extragivarna på samma plats som en annan station (…_OptX2, …_IoT).
 */
export function parseStations(json) {
  const out = [];
  for (const f of json.features ?? []) {
    const p = f.properties ?? {};
    const name = p.name ?? "";
    if (p.collectionStatus !== "GATHERING") continue;
    if (/^TEST/i.test(name) || /_LA(\d|MID)/.test(name) || /^EF[A-Z]{2}_/.test(name)) continue;
    if (/tunneli/i.test(name) || /_(Opt|IoT)/i.test(name)) continue;
    const [lon, lat] = f.geometry?.coordinates ?? [];
    if (!Number.isFinite(lat) || !Number.isFinite(lon)) continue;
    out.push([p.id ?? f.id, stationName(name), round3(lat), round3(lon)]);
  }
  return out;
}

/**
 * "vt1_Espoo_Nupuri" blir "Espoo Nupuri": utan vägnumret och understrecken,
 * och Fintraffics förkortning Hki utskriven.
 */
export function stationName(name) {
  return name
    .replace(/^(vt|kt|st|yt|mt)\d+_/i, "")
    .replace(/_/g, " ")
    .replace(/^Hki /, "Helsinki ")
    .trim();
}

/**
 * Avståndet i km från (lat, lon) till en linje av [lat, lon]-par: närmaste
 * punkten på något av linjens stycken, i ett plant system kring platsen
 * (gott nog för några tiotal km).
 */
export function kmToLine(line, lat, lon) {
  const kx = 111.32 * Math.cos((lat * Math.PI) / 180);
  const ky = 110.57;
  const xy = ([a, b]) => [(b - lon) * kx, (a - lat) * ky];
  let best = Infinity;
  let prev = xy(line[0]);
  if (line.length === 1) return Math.hypot(...prev);
  for (let i = 1; i < line.length; i++) {
    const next = xy(line[i]);
    best = Math.min(best, segment(prev, next));
    prev = next;
  }
  return best;
}

/** Avståndet från origo till stycket a–b. */
function segment([ax, ay], [bx, by]) {
  const dx = bx - ax;
  const dy = by - ay;
  const len = dx * dx + dy * dy;
  const t = len === 0 ? 0 : Math.max(0, Math.min(1, -(ax * dx + ay * dy) / len));
  return Math.hypot(ax + t * dx, ay + t * dy);
}

export function km(lat1, lon1, lat2, lon2) {
  return kmToLine([[lat2, lon2]], lat1, lon1);
}

/** Sträckorna inom SECTION_KM med väglag som inte är normalt, som Trafikverkets RoadCondition. */
export function nearSections(sections, conditions, lat, lon) {
  const out = [];
  for (const s of sections) {
    const c = conditions[s.id];
    if (!c || kmToLine(s.line, lat, lon) > SECTION_KM) continue;
    const [code, surface] = c;
    const cause = CAUSES[surface];
    out.push({
      RoadNumber: s.road,
      LocationText: s.place,
      ConditionCode: code,
      ConditionText: CONDITIONS[code === 3 ? "EXTREMELY_POOR_CONDITION" : "POOR_CONDITION"][1],
      ...(cause ? { Cause: cause } : {}),
    });
  }
  return out;
}

/** De [n] närmaste stationerna inom STATION_KM: [[id, namn, lat, lon, km]], närmast först. */
export function nearStations(stations, lat, lon, n = 3) {
  return stations
    .map((s) => [...s, km(lat, lon, s[2], s[3])])
    .filter((s) => s[4] <= STATION_KM)
    .sort((a, b) => a[4] - b[4])
    .slice(0, n);
}

/** Mätningar äldre än så räknas inte (en givare som slutat skicka). */
export const STALE_MS = 2 * 3600_000;

/**
 * En stations mätningar (Digitraffics stations/{id}/data) som Trafikverkets
 * WeatherMeasurepoint: luften, daggpunkten, vägbanan och nederbörden.
 * SADE: 0 uppehåll, 1–3 regn (svagt, måttligt, kraftigt), 4–6 snö eller
 * snöblandat.
 */
export function measurepoint([, name, lat, lon], data, now) {
  const values = {};
  for (const v of data?.sensorValues ?? []) {
    if (!Number.isFinite(v.value)) continue;
    if (v.measuredTime && now - Date.parse(v.measuredTime) > STALE_MS) continue;
    values[v.name] = v.value;
  }
  const air = values.ILMA;
  const dew = values.KASTEPISTE;
  const surface = values.TIE_1;
  const rain = values.SADE;
  const observation = {
    Weather: { Precipitation: !(rain > 0) ? "no" : rain >= 4 ? "snow" : "rain" },
  };
  if (air !== undefined || dew !== undefined) {
    observation.Air = {
      ...(air !== undefined ? { Temperature: { Value: air } } : {}),
      ...(dew !== undefined ? { Dewpoint: { Value: dew } } : {}),
    };
  }
  if (surface !== undefined) observation.Surface = { Temperature: { Value: surface } };
  return {
    Name: name,
    Geometry: { WGS84: `POINT (${lon} ${lat})` },
    Observation: observation,
  };
}
