/**
 * Vädervarningar i Norge (MET Norway, MetAlerts), Finland (FMI, CAP) och
 * Danmark (DMI, bara via MeteoAlarm), gjorda till samma form och översatta
 * till appens språk. SMHI:s hämtar telefonen själv som förut. Appen har
 * frågat i Danmark sedan 1.8.1 (konturen finns i appen), så de apparna får
 * Danmarks varningar utan ny version.
 *
 * MeteoAlarms villkor (meteoalarm.org/en/live/page/terms-and-conditions,
 * punkt 5, lästa 2026-11-13) och hur de uppfylls: CC BY 4.0 plus
 * (1) ändrad information visas med originalet oförändrat: DMI:s egen
 * rubrik och texter (dansk eller engelsk) står kvar, bara typen översätts;
 * (2) vädertjänstens namn: källan är "DMI"; (3) när varningen utfärdades
 * och (4) länken www.meteoalarm.org: i avsnittet SOURCE sist i varningen,
 * tillsammans med (6) deras friskrivning ordagrant (på engelska, så som
 * den står i villkoren); (5) realtid (i snitt under 5 min, aldrig över
 * 10): flödet frågas var 4:e minut (DK_FRESH_MS). Appens egen väntan
 * (15 min öppen, en gång i timmen i bakgrunden) är inte med i det.
 *
 * Danmarks områden har inga ytor i flödet, bara koder (EMMA_ID): ytorna
 * står i data/meteoalarm-dk.json (MeteoAlarms geocodes.json). De är
 * förenklade, så kuststäder (Rønne, Helsingør) och gränsorter (Padborg)
 * kan hamna strax utanför sitt landområde: se dkAreasAt.
 *
 * Flödena sparas tolkade (per datacenter) och kollas var 15:e minut, som
 * appen kollar SMHI: med ETag/Last-Modified, så att de bara tolkas om när
 * källan publicerat något nytt (FMI:s ~1,6 MB tar ~30 ms CPU att tolka,
 * en 304 nästan inget). FMI:s flöde har alla tre språken i varje
 * varning, så ett flöde räcker; MET:s hämtas per språk (no, en; ~3 kB).
 * Frågan per position letar sedan bara upp ytorna som innehåller punkten.
 * FMI:s ytor (kommunerna, ~26 000 punkter en vanlig dag) är för stora att
 * skicka till telefonen, därför görs det här.
 *
 * Bara land: varningarna till sjöss tas inte med (inte heller SMHI:s).
 * Danmarks kustområden (DK801–DK820) tas med: de gäller vattenståndet
 * vid kusten, inte sjöfarten.
 *
 * Språket: texterna på appens språk när källan har det (MET: norska och
 * engelska; FMI: finska, svenska och engelska), annars engelska. Rubriken
 * (typen) och rubrikerna i texten översätts alltid här, så att en finsk
 * användare i Norge får "Keltainen varoitus: Kova tuuli" med MET:s
 * engelska text under (användarens beslut 2026-11-09).
 */

import dkGeo from "../data/meteoalarm-dk.json" with { type: "json" };

/** Hur ofta källan frågas om något ändrats. */
export const FRESH_MS = 15 * 60_000;

/** Danmark: MeteoAlarm kräver i snitt under 5 minuters fördröjning. */
export const DK_FRESH_MS = 4 * 60_000;

/** Hur länge den tolkade listan sparas i cachen (frågas om med ETag). */
export const KEEP_SECONDS = 24 * 3600;

/** Grov ruta per land (syd, nord, väst, öst), som cloudCountries i appen. */
export const WARNING_COUNTRIES = {
  fi: [59.5, 70.2, 19.0, 31.7],
  no: [57.8, 71.3, 4.0, 31.2],
  dk: [54.4, 57.9, 7.8, 15.3],
};

export const LANGS = ["sv", "en", "nb", "da", "fi"];

/** Källans språk för appens: eget om det finns, annars engelska. */
export function sourceLang(country, lang) {
  if (country === "no") return lang === "nb" ? "no" : "en";
  if (country === "dk") return lang === "da" ? "da-DK" : "en-GB";
  return { fi: "fi-FI", sv: "sv-FI" }[lang] ?? "en-GB";
}

/** Flödet som har landets texter på [src]: MET ett per språk, FMI och MeteoAlarm ett för alla. */
export const feedId = (country, src) => (country === "no" ? `no-${src}` : country);

/** Källans språk motsvarar appens (då används källans namn på händelsen). */
const sameLang = (src, lang) => src.slice(0, 2) === (lang === "nb" ? "no" : lang);

/** Typerna vi översätter själva; okända får källans namn. */
export const TYPE_NAMES = {
  wind: { sv: "Kraftig vind", en: "Strong wind", nb: "Kraftig vind", da: "Kraftig vind", fi: "Kova tuuli" },
  rain: { sv: "Mycket regn", en: "Heavy rain", nb: "Mye regn", da: "Kraftig regn", fi: "Rankkasade" },
  flood: { sv: "Översvämning", en: "Flooding", nb: "Flom", da: "Oversvømmelse", fi: "Tulva" },
  snow: { sv: "Mycket snö", en: "Heavy snow", nb: "Mye snø", da: "Kraftigt snefald", fi: "Runsas lumisade" },
  blowingSnow: { sv: "Snöfok", en: "Blowing snow", nb: "Snøfokk", da: "Snefygning", fi: "Lumipyry" },
  ice: { sv: "Halka", en: "Icy roads", nb: "Glatte veier", da: "Glatte veje", fi: "Liukkaus" },
  pedestrian: {
    sv: "Halt för fotgängare",
    en: "Slippery for pedestrians",
    nb: "Glatt for fotgjengere",
    da: "Glat for fodgængere",
    fi: "Huono jalankulkusää",
  },
  traffic: {
    sv: "Dåligt körväder",
    en: "Poor driving conditions",
    nb: "Vanskelige kjøreforhold",
    da: "Vanskelige køreforhold",
    fi: "Huono ajokeli",
  },
  thunder: { sv: "Åska", en: "Thunderstorms", nb: "Tordenvær", da: "Tordenvejr", fi: "Ukkonen" },
  fire: { sv: "Brandrisk", en: "Fire risk", nb: "Brannfare", da: "Brandfare", fi: "Maastopalovaara" },
  heat: { sv: "Höga temperaturer", en: "High temperatures", nb: "Høye temperaturer", da: "Høje temperaturer", fi: "Helle" },
  cold: { sv: "Sträng kyla", en: "Severe cold", nb: "Sterk kulde", da: "Streng kulde", fi: "Kova pakkanen" },
  stormSurge: { sv: "Högt vattenstånd", en: "High water levels", nb: "Stormflo", da: "Forhøjet vandstand", fi: "Korkea vedenpinta" },
  avalanche: { sv: "Lavinfara", en: "Avalanche danger", nb: "Snøskredfare", da: "Lavinefare", fi: "Lumivyöryvaara" },
};

/** Rubrikerna i texten (koderna som SMHI:s där de finns). */
export const SECTION_TITLES = {
  HAPPENS: { sv: "Vad händer?", en: "What is happening?", nb: "Hva skjer?", da: "Hvad sker der?", fi: "Mitä tapahtuu?" },
  AFFECT: {
    sv: "Vad kan det leda till?",
    en: "What could it lead to?",
    nb: "Hva kan det føre til?",
    da: "Hvad kan det føre til?",
    fi: "Mitä siitä voi seurata?",
  },
  ADVICE: {
    sv: "Vad ska jag tänka på?",
    en: "What should I think about?",
    nb: "Hva bør jeg tenke på?",
    da: "Hvad skal jeg være opmærksom på?",
    fi: "Mihin kannattaa varautua?",
  },
  // MeteoAlarms krav: originalrubriken, utfärdad, länken och friskrivningen.
  SOURCE: {
    sv: "Om varningen",
    en: "About this warning",
    nb: "Om farevarselet",
    da: "Om varslet",
    fi: "Tietoa varoituksesta",
  },
};

/** "Utfärdad 13 nov. 14:05" (dansk tid), före tiden. */
const ISSUED = { sv: "Utfärdad", en: "Issued", nb: "Utstedt", da: "Udsendt", fi: "Annettu" };
const LOCALES = { sv: "sv-SE", en: "en-GB", nb: "nb-NO", da: "da-DK", fi: "fi-FI" };

/** MeteoAlarms friskrivning, ordagrant ur villkoren (punkt 5). */
export const METEOALARM_DISCLAIMER =
  "Time delays between this website and the www.meteoalarm.org website are possible. " +
  "For the most up-to-date awareness information as published by the participating " +
  "National Meteorological and Hydrological Services, please refer to www.meteoalarm.org.";

/** MET:s typer (awareness_type/event); gale, icing och polarLow gäller havet. */
const MET_TYPES = {
  wind: "wind",
  rain: "rain",
  rainFlood: "flood",
  snow: "snow",
  blowingSnow: "blowingSnow",
  ice: "ice",
  lightning: "thunder",
  forestFire: "fire",
  stormSurge: "stormSurge",
  avalanches: "avalanche",
};

/** FMI:s eventCode; de som börjar på "sea" gäller havet. */
const FMI_TYPES = {
  wind: "wind",
  rain: "rain",
  thunderStorm: "thunder",
  trafficWeather: "traffic",
  pedestrianSafety: "pedestrian",
  forestFireWeather: "fire",
  grassFireWeather: "fire",
  hotWeather: "heat",
  coldWeather: "cold",
  floodLevel: "flood",
};

/**
 * MeteoAlarms awareness_type ("1; Wind"). snow-ice (2) är både snöfall och
 * isbark: DMI:s eget namn används. Dimma (4) och havet saknar egen typ.
 */
const METEOALARM_TYPES = {
  1: "wind",
  3: "thunder",
  5: "heat",
  6: "cold",
  7: "stormSurge",
  8: "fire",
  9: "avalanche",
  10: "rain",
  12: "flood",
  13: "flood",
};

const LEVELS = { yellow: 1, orange: 2, red: 3 };

/**
 * MET:s current.json (GeoJSON, på [src]: "no" eller "en") → [{id, source,
 * level, type, event, area, start, end, sections: [[kod, texter]], bbox,
 * polygons}]. Texterna (event, area och i sections) är {språk: text}, så
 * att FMI:s tre språk ryms i samma lista. polygons: GeoJSON-ytor (ringar
 * med [lon, lat]).
 */
export function parseMet(json, src = "en") {
  const t = (text) => ({ [src]: text });
  const out = [];
  for (const f of json.features ?? []) {
    const p = f.properties ?? {};
    if (p.status && p.status !== "Actual") continue;
    if (p.type === "Cancel") continue;
    if (p.geographicDomain && p.geographicDomain !== "land") continue;
    // "2; yellow; Moderate"
    const level = LEVELS[String(p.awareness_level ?? "").split(";")[1]?.trim()];
    if (!level) continue;
    const polygons = geoPolygons(f.geometry);
    if (!polygons.length) continue;
    const [start, end] = f.when?.interval ?? [];
    out.push({
      // MET byter id när varningen uppdateras; typen och fylkena håller
      // ihop samma varning (och är desamma på norska och engelska), så att
      // notisen inte kommer igen för en ändrad text eller ett annat språk.
      id: `no-${p.event}-${hash([...(p.county ?? [])].sort().join(",") || (p.area ?? ""))}`,
      source: "MET Norway",
      level,
      type: MET_TYPES[p.event] ?? null,
      event: t(clean(p.eventAwarenessName ?? p.event ?? "")),
      area: t(clean(p.area ?? "")),
      start: start ?? null,
      end: end ?? p.eventEndingTime ?? null,
      sections: sections([
        ["HAPPENS", t(p.description)],
        ["AFFECT", t(p.consequences)],
        ["ADVICE", t(p.instruction)],
      ]),
      bbox: bounds(polygons),
      polygons,
    });
  }
  return out;
}

/** GeoJSON Polygon/MultiPolygon → lista av ytor (ringar med [lon, lat]). */
function geoPolygons(g) {
  const list = g?.type === "Polygon" ? [g.coordinates] : g?.type === "MultiPolygon" ? g.coordinates : [];
  return list.map((rings) => rings.map((ring) => ring.map(([x, y]) => [round4(x), round4(y)])));
}

/** Fyra decimaler (~10 m): FMI ger sex, och listan sparas tolkad. */
const round4 = (v) => Math.round(Number(v) * 1e4) / 1e4;

/** Rutan runt ytorna, [syd, nord, väst, öst]: de flesta hoppas över utan att räkna. */
export function bounds(polygons) {
  let s = 90, n = -90, w = 180, e = -180;
  for (const rings of polygons) {
    for (const [x, y] of rings[0] ?? []) {
      if (y < s) s = y;
      if (y > n) n = y;
      if (x < w) w = x;
      if (x > e) e = x;
    }
  }
  return [s, n, w, e];
}

/**
 * FMI:s Atom-flöde (hela CAP-meddelandet ligger i varje entry, med alla
 * tre språken: fi-FI, sv-FI och en-GB) → samma form som parseMet, med
 * texterna på alla tre.
 */
export function parseFmiWarnings(xml) {
  const out = [];
  // Kommunernas konturer återkommer i flera varningar (samma 33 kommuner
  // i tre dagars trafikvarningar): varje läses en gång per flöde.
  const shapes = new Map();
  for (const entry of xml.split("<entry>").slice(1)) {
    if (tag(entry, "status") !== "Actual" || tag(entry, "msgType") === "Cancel") continue;
    const infos = entry.split("<info>").slice(1);
    // Nivån, typen och ytorna är desamma på alla språk: ur den första.
    const first = infos[0];
    if (!first) continue;
    const code = /<eventCode>[\s\S]*?<value>([^<]*)<\/value>/.exec(first)?.[1] ?? "";
    if (code.startsWith("sea")) continue;
    const level = LEVELS[param(first, "color")];
    if (!level) continue;
    const polygons = [];
    for (const area of first.split("<area>").slice(1)) {
      const at = area.indexOf("<polygon>");
      if (at < 0) continue;
      const text = area.slice(at + 9, area.indexOf("</polygon>", at));
      // Kommunnumret (geocode) som nyckel, annars konturen själv.
      const key = /<value>([^<]*)<\/value>/.exec(area)?.[1] ?? text;
      let ring = shapes.get(key);
      if (!ring) {
        ring = fmiRing(text);
        shapes.set(key, ring);
      }
      if (ring.length >= 3) polygons.push([ring]);
    }
    if (!polygons.length) continue;
    const event = {}, area = {}, happens = {}, affect = {}, advice = {};
    for (const info of infos) {
      const lang = tag(info, "language");
      if (!lang) continue;
      // "Keltainen tuulivaroitus maa-alueille: Pohjois-Lappi, ma 14.44 - 23.00":
      // området står mellan kolonet och sista kommat.
      const headline = decode(tag(info, "headline") ?? "");
      const colon = headline.indexOf(": ");
      const comma = headline.lastIndexOf(", ");
      area[lang] = clean(colon >= 0 && comma > colon ? headline.slice(colon + 2, comma) : "");
      const name = decode(tag(info, "event") ?? "");
      event[lang] = clean(name);
      // "Tuulivaroitus maa-alueille: Länsituuli on …": händelsen igen först.
      let description = decode(tag(info, "description") ?? "");
      if (description.startsWith(`${name}: `)) description = description.slice(name.length + 2);
      happens[lang] = description;
      affect[lang] = decode(param(info, "typicalImpacts") ?? "");
      advice[lang] = decode(tag(info, "instruction") ?? "");
    }
    const identifier = tag(entry, "identifier") ?? "";
    out.push({
      // Sista delen av FMI:s id är densamma i alla versioner av varningen.
      id: `fi-${identifier.split(".").pop()}`,
      source: "FMI",
      level,
      type: FMI_TYPES[code] ?? null,
      event,
      area,
      start: tag(first, "onset") ?? null,
      end: tag(first, "expires") ?? null,
      sections: sections([
        ["HAPPENS", happens],
        ["AFFECT", affect],
        ["ADVICE", advice],
      ]),
      // Ur kommunernas rutor: samma kommun i flera varningar räknas en gång.
      bbox: boxOf(polygons),
      polygons,
    });
  }
  return out;
}

/**
 * MeteoAlarms JSON för ett land (feeds-denmark: varje varning på da-DK och
 * en-GB) → samma form som parseMet, men med områdets koder (codes, EMMA_ID)
 * i stället för ytor, och när varningen utfärdades (issued). Gröna
 * ("ingen varning") och avlysta hoppas över.
 */
export function parseMeteoAlarm(json) {
  const out = [];
  for (const { alert: a } of json.warnings ?? []) {
    if (!a || a.status !== "Actual" || a.msgType === "Cancel") continue;
    const infos = a.info ?? [];
    const first = infos[0];
    if (!first) continue;
    const params = (info) => Object.fromEntries((info.parameter ?? []).map((p) => [p.valueName, p.value]));
    const p = params(first);
    // "2; yellow; Moderate" (Norge skriver "Yellow").
    const level = LEVELS[String(p.awareness_level ?? "").split(";")[1]?.trim().toLowerCase()];
    if (!level) continue;
    const codes = [];
    for (const area of first.area ?? []) {
      for (const g of area.geocode ?? []) if (g.valueName === "EMMA_ID" && DK_AREAS.has(g.value)) codes.push(g.value);
    }
    if (!codes.length) continue;
    const kind = parseInt(String(p.awareness_type ?? ""), 10);
    const event = {}, area = {}, headline = {}, happens = {}, affect = {}, advice = {};
    for (const info of infos) {
      const lang = info.language;
      if (!lang) continue;
      // DMI skriver allvaret först: "Moderate Kraftig vind".
      event[lang] = clean(String(info.event ?? "").replace(/^(Minor|Moderate|Severe|Extreme)\s+/, ""));
      area[lang] = clean((info.area ?? []).map((x) => x.areaDesc).filter(Boolean).join(", "));
      headline[lang] = String(info.headline ?? "").trim();
      happens[lang] = info.description;
      affect[lang] = params(info).impacts;
      advice[lang] = info.instruction;
    }
    out.push({
      // Samma varning får nytt identifier när DMI uppdaterar den: typen och
      // områdena håller ihop den, som MET:s.
      id: `dk-${kind || "x"}-${hash([...codes].sort().join(","))}`,
      source: "DMI",
      level,
      type: METEOALARM_TYPES[kind] ?? null,
      event,
      area,
      headline,
      issued: a.sent ?? null,
      start: first.onset ?? first.effective ?? null,
      end: first.expires ?? null,
      sections: sections([
        ["HAPPENS", happens],
        ["AFFECT", affect],
        ["ADVICE", advice],
      ]),
      codes,
    });
  }
  return out;
}

/** Danmarks områden: kod → {name, polygons, bbox}, land (DK001–008) och kust (DK8xx). */
export const DK_AREAS = new Map(
  dkGeo.features.map((f) => {
    const polygons = geoPolygons(f.geometry);
    return [f.properties.code, { name: f.properties.name, polygons, bbox: bounds(polygons) }];
  }),
);

/** Kustområdena (DK801–DK820); landområdena är DK001–DK008. */
const isCoast = (code) => code >= "DK800";

/**
 * Danmarks områden (koder) som gäller [lat], [lon]. Ytorna är förenklade:
 * ligger punkten inte i något landområde tas det närmaste, inom 5 km om
 * punkten ligger i ett kustområde (Rønne, Helsingør, Svaneke) och annars
 * inom 2 km (Padborg 1,4 km; Flensburg 3,2 km och Helsingborg 4,8 km
 * hamnar utanför).
 */
export function dkAreasAt(lat, lon) {
  const found = new Set();
  for (const [code, a] of DK_AREAS) {
    const [s, n, w, e] = a.bbox;
    if (lat < s || lat > n || lon < w || lon > e) continue;
    if (insideAny(a.polygons, lat, lon)) found.add(code);
  }
  if ([...found].some((c) => !isCoast(c))) return found;
  const reach = found.size ? 5 : 2;
  let best = null, bestKm = reach;
  for (const [code, a] of DK_AREAS) {
    if (isCoast(code)) continue;
    const km = distanceKm(a.polygons, lat, lon);
    if (km < bestKm) [best, bestKm] = [code, km];
  }
  if (best) found.add(best);
  return found;
}

/** Kortaste avståndet i km från punkten till ytornas kanter (platt jord, räcker på några km). */
function distanceKm(polygons, lat, lon) {
  const k = 111.2 * Math.cos((lat * Math.PI) / 180);
  let best = Infinity;
  for (const rings of polygons) {
    for (const ring of rings) {
      for (let i = 0; i + 1 < ring.length; i++) {
        const ax = (ring[i][0] - lon) * k, ay = (ring[i][1] - lat) * 111.2;
        const bx = (ring[i + 1][0] - lon) * k, by = (ring[i + 1][1] - lat) * 111.2;
        const dx = bx - ax, dy = by - ay, length = dx * dx + dy * dy;
        const t = length === 0 ? 0 : Math.min(1, Math.max(0, -(ax * dx + ay * dy) / length));
        best = Math.min(best, Math.hypot(ax + t * dx, ay + t * dy));
      }
    }
  }
  return best;
}

/**
 * FMI:s kontur "lat,lon lat,lon …" → en ring av [lon, lat] med fyra
 * decimaler. Läser siffrorna tecken för tecken: att dela upp texten i
 * småbitar tog det mesta av tolkningens ~30 ms CPU (26 000 punkter).
 */
export function fmiRing(text) {
  const ring = [];
  let lat = NaN;
  let value = 0, scale = 0, sign = 1, digits = false;
  const end = () => {
    if (!digits) return;
    const v = (sign * value) / (scale || 1);
    if (Number.isNaN(lat)) {
      lat = v;
    } else {
      ring.push([Math.round(v * 1e4) / 1e4, Math.round(lat * 1e4) / 1e4]);
      lat = NaN;
    }
    value = 0;
    scale = 0;
    sign = 1;
    digits = false;
  };
  for (let i = 0; i < text.length; i++) {
    const c = text.charCodeAt(i);
    if (c >= 48 && c <= 57) {
      value = value * 10 + (c - 48);
      if (scale) scale *= 10;
      digits = true;
    } else if (c === 46) {
      scale = 1; // decimalpunkten
    } else if (c === 45) {
      sign = -1;
    } else {
      end(); // komma mellan lat och lon, mellanslag mellan punkterna
    }
  }
  end();
  return ring;
}

function tag(xml, name) {
  return new RegExp(`<${name}>([^<]*)</${name}>`).exec(xml)?.[1]?.trim();
}

function param(info, name) {
  return new RegExp(`<valueName>${name}</valueName>\\s*<value>([^<]*)</value>`).exec(info)?.[1]?.trim();
}

/** XML:s fem tecken (FMI skriver t.ex. &gt; i texterna). */
function decode(s) {
  return s
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&apos;/g, "'")
    .replace(/&amp;/g, "&");
}

function clean(s) {
  const t = String(s).trim();
  return t.endsWith(".") ? t.slice(0, -1) : t;
}

/** [[kod, {språk: text}]] utan tomma texter och rubriker utan text. */
function sections(list) {
  const out = [];
  for (const [code, texts] of list) {
    const kept = {};
    for (const [lang, text] of Object.entries(texts)) {
      const t = String(text ?? "").trim();
      if (t) kept[lang] = t;
    }
    if (Object.keys(kept).length) out.push([code, kept]);
  }
  return out;
}

/** Texten på [src], annars engelska, annars den som finns. */
function pick(texts, src) {
  return texts?.[src] ?? texts?.["en-GB"] ?? texts?.en ?? Object.values(texts ?? {})[0] ?? "";
}

/** Kort, stabil hash (FNV-1a) för id:n. */
function hash(s) {
  let h = 0x811c9dc5;
  for (const c of s) h = Math.imul(h ^ c.codePointAt(0), 0x01000193);
  return (h >>> 0).toString(36);
}

/**
 * Listan som den sparas i cachen: varje ring en gång (FMI upprepar samma
 * kommuner i varje varning, 2026-11-14 var 7 543 av 19 552 punkter unika),
 * och ytorna som index i rings. unpackList ger samma lista tillbaka, med
 * delade ringar.
 */
export function packList(list) {
  const rings = [];
  const index = new Map();
  const at = (ring) => {
    let i = index.get(ring);
    if (i === undefined) {
      i = rings.push(ring) - 1;
      index.set(ring, i);
    }
    return i;
  };
  return { rings, list: list.map((w) => (w.polygons ? { ...w, polygons: w.polygons.map((rs) => rs.map(at)) } : w)) };
}

export function unpackList({ rings, list }) {
  return list.map((w) => (w.polygons ? { ...w, polygons: w.polygons.map((rs) => rs.map((i) => rings[i])) } : w));
}

/**
 * Rutan runt en ring, räknad en gång och sparad så länge ringen finns i
 * minnet: en punkt i Rovaniemi testades förut mot alla kommuner i varningen
 * (~8 ms), nu bara mot dem vars ruta den ligger i.
 */
const BOXES = new WeakMap();

function ringBox(ring) {
  let box = BOXES.get(ring);
  if (!box) {
    box = bounds([[ring]]);
    BOXES.set(ring, box);
  }
  return box;
}

/** Rutan runt ytorna, ur ringarnas sparade rutor (som bounds, men varje ring räknas en gång). */
function boxOf(polygons) {
  let s = 90, n = -90, w = 180, e = -180;
  for (const rings of polygons) {
    if (!rings.length) continue;
    const [rs, rn, rw, re] = ringBox(rings[0]);
    if (rs < s) s = rs;
    if (rn > n) n = rn;
    if (rw < w) w = rw;
    if (re > e) e = re;
  }
  return [s, n, w, e];
}

/** Punkten i någon av ytorna (ringar med [lon, lat], hål efter den första). */
export function insideAny(polygons, lat, lon) {
  for (const rings of polygons) {
    if (!rings.length) continue;
    const [s, n, w, e] = ringBox(rings[0]);
    if (lat < s || lat > n || lon < w || lon > e || !inRing(rings[0], lat, lon)) continue;
    if (rings.slice(1).some((r) => inRing(r, lat, lon))) continue;
    return true;
  }
  return false;
}

function inRing(ring, lat, lon) {
  let inside = false;
  for (let i = 0, j = ring.length - 1; i < ring.length; j = i++) {
    const [xi, yi] = ring[i];
    const [xj, yj] = ring[j];
    if (yi > lat !== yj > lat && lon < ((xj - xi) * (lat - yi)) / (yj - yi) + xi) inside = !inside;
  }
  return inside;
}

/**
 * Varningarna i [all] som gäller [lat], [lon] och inte gått ut vid [now],
 * översatta till appens [lang] (källans texter är redan på [src]).
 */
export function localize(all, lat, lon, now, lang, src, codesAt = null) {
  const out = [];
  for (const w of all) {
    const end = Date.parse(w.end ?? "");
    if (end < now) continue;
    // Danmark: områdets koder (codesAt ur dkAreasAt), inga ytor.
    let area = pick(w.area, src);
    if (w.codes) {
      const hit = w.codes.find((c) => codesAt?.has(c));
      if (!hit) continue;
      // DMI:s areaDesc är ofta "All areas": namnet på platsens område säger mer.
      area = DK_AREAS.get(w.codes.find((c) => codesAt.has(c) && !isCoast(c)) ?? hit)?.name ?? area;
    } else {
      const [s, n, west, east] = w.bbox ?? [-90, 90, -180, 180];
      if (lat < s || lat > n || lon < west || lon > east) continue;
      if (!insideAny(w.polygons, lat, lon)) continue;
    }
    // MET:s egna namn ("Kraftige vindkast") när de är på appens språk,
    // annars typen översatt här; okänd typ: källans namn.
    const own = w.source === "MET Norway" && sameLang(src, lang);
    out.push({
      id: w.id,
      source: w.source,
      level: ["yellow", "orange", "red"][w.level - 1],
      event: (!own && TYPE_NAMES[w.type]?.[lang]) || pick(w.event, src),
      area,
      start: utc(w.start),
      end: utc(w.end),
      sections: [
        ...w.sections.map(([code, texts]) => ({ code, title: SECTION_TITLES[code][lang], text: pick(texts, src) })),
        ...(w.codes ? [{ code: "SOURCE", title: SECTION_TITLES.SOURCE[lang], text: meteoAlarmNote(w, lang, src) }] : []),
      ],
    });
  }
  return out;
}

/**
 * MeteoAlarms krav sist i varningen: DMI:s rubrik oförändrad, när den
 * utfärdades (dansk tid), länken och friskrivningen.
 */
function meteoAlarmNote(w, lang, src) {
  const lines = [];
  const headline = pick(w.headline, src);
  if (headline) lines.push(headline);
  const ms = Date.parse(w.issued ?? "");
  if (Number.isFinite(ms)) {
    const time = new Intl.DateTimeFormat(LOCALES[lang] ?? "en-GB", {
      day: "numeric",
      month: "short",
      hour: "2-digit",
      minute: "2-digit",
      timeZone: "Europe/Copenhagen",
    }).format(ms);
    lines.push(`${ISSUED[lang] ?? ISSUED.en} ${time} (DMI, www.meteoalarm.org)`);
  } else {
    lines.push("DMI, www.meteoalarm.org");
  }
  lines.push(METEOALARM_DISCLAIMER);
  return lines.join("\n");
}

/** Tiden i UTC ("…Z"): Android läser den utan tidszon (WarningCheck.time). */
function utc(t) {
  const ms = Date.parse(t ?? "");
  return Number.isFinite(ms) ? new Date(ms).toISOString() : null;
}

/**
 * Hämtar och tolkar flödet [id] (feedId). [prev]: {etag, modified} från
 * förra gången, så att källan kan svara 304. Ger {list, etag, modified},
 * {same: true} om inget ändrats, eller null om källan inte svarar.
 */
export async function fetchFeed(id, net, userAgent, prev) {
  const url = id === "fi"
    ? "https://alerts.fmi.fi/cap/feed/atom_en-GB.xml"
    : id === "dk"
    ? "https://feeds.meteoalarm.org/api/v1/warnings/feeds-denmark"
    : `https://api.met.no/weatherapi/metalerts/2.0/current.json?lang=${id.slice(3)}&geographicDomain=land`;
  const headers = { "User-Agent": userAgent };
  if (prev?.etag) headers["If-None-Match"] = prev.etag;
  if (prev?.modified) headers["If-Modified-Since"] = prev.modified;
  const r = await net(url, { headers });
  if (r.status === 304 && prev) return { same: true };
  if (r.status !== 200) return null;
  const list = id === "fi"
    ? parseFmiWarnings(await r.text())
    : id === "dk"
    ? parseMeteoAlarm(await r.json())
    : parseMet(await r.json(), id.slice(3));
  return { list, etag: r.headers.get("ETag"), modified: r.headers.get("Last-Modified") };
}
