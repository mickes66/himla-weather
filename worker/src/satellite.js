/**
 * Satellitens värmebild för molnen just nu (EUMETSAT, MTG FCI IR 10,5 µm)
 * via EUMETViews kartjänst (WMS GetFeatureInfo, inget konto).
 *
 * Varför: SMHI-stationens molnmätare ser inte ett tjockt molntäcke högt
 * upp; den rapporterar luckor och appen sa "Halvklart" under grå himmel.
 * Tjocka höga moln är kalla överst (−25 … −50 °C), klart är marken
 * (0 … +5 °C i november). Testat mot användarens rapporter och
 * väderkontrollens svar: vader/scripts/satellit_ir.py,
 * resultat/satellit-ir.txt.
 *
 * Bara bilden på hel timme: EUMETSAT:s datapolicy (art. 4–5) gör
 * timbilderna till "Core", fria under CC BY 4.0 oavsett fördröjning;
 * bilderna var 10:e minut inom en timme är "Recommended" (licens). Källan
 * anges i appen: "Innehåller modifierad EUMETSAT Meteosat-data".
 *
 * Positionen avrundas till en ruta på 0,1° (~10 km) innan frågan går
 * vidare, så EUMETSAT får bara rutan och alla i den delar svaret.
 */

export const SAT_LAYER = "mtg_fd:ir105_hrfi";
const WMS = "https://view.eumetsat.int/geoserver/ows";

/** Rutans storlek (grader). */
export const SAT_GRID = 0.1;

/** Höga moln syns för långt norrut på våra breddgrader (parallax, ~15 km
 * för moln på 9 km vid 59°N): värmebilden läses också så här långt norr
 * om rutan, och appen tar den kallaste. */
export const SAT_NORTH = 0.13;

/** Hur långt bort satelliten ser (grader från punkten under den). MTG står
 * över 0° N, 0° O och ser jorden ut till ~81°; där bortom (Amerika,
 * Ostasien, Australien) finns ingen bild. Norden ligger innanför, Svalbard
 * på ~79°. Samma gräns i appen: satelliteCovers i observed.dart. */
export const SAT_REACH = 80;

/** Ser satelliten platsen? (cos av vinkeln från punkten under den) */
export function satCovers(lat, lon) {
  const rad = Math.PI / 180;
  return Math.cos(lat * rad) * Math.cos(lon * rad) >= Math.cos(SAT_REACH * rad);
}

/** Timbilden finns i kartjänsten ungefär en halvtimme efter. */
export const SAT_DELAY_MS = 40 * 60 * 1000;

const HOUR = 3600 * 1000;

/** Senaste timbilden som bör finnas vid `now` (ms), som ms. */
export function satHour(now) {
  return Math.floor((now - SAT_DELAY_MS) / HOUR) * HOUR;
}

/** Rutans mittpunkt (en decimal). */
export function satCell(value) {
  return Math.round(value / SAT_GRID) / 10;
}

/** Gråvärdet (0–255) i °C: teckenförklaringen går −80 … +30 °C. */
export function grayToC(gray) {
  return Math.round((-80 + (110 * gray) / 255) * 10) / 10;
}

export function satUrl(lat, lon, time) {
  const q = new URLSearchParams({
    service: "WMS",
    version: "1.3.0",
    request: "GetFeatureInfo",
    LAYERS: SAT_LAYER,
    QUERY_LAYERS: SAT_LAYER,
    CRS: "EPSG:4326",
    BBOX: `${(lat - 0.05).toFixed(2)},${(lon - 0.05).toFixed(2)},${(lat + 0.05).toFixed(2)},${(lon + 0.05).toFixed(2)}`,
    WIDTH: "3",
    HEIGHT: "3",
    I: "1",
    J: "1",
    INFO_FORMAT: "application/json",
    TIME: time,
  });
  return `${WMS}?${q}`;
}

/** Gråvärdet ur svaret, eller null (bilden finns inte än: XML-fel). */
export function parseGray(body) {
  try {
    const g = JSON.parse(body)?.features?.[0]?.properties?.GRAY_INDEX;
    return Number.isFinite(g) ? g : null;
  } catch {
    return null;
  }
}
