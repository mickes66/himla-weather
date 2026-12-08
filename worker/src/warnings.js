/**
 * Vädervarningar i Norge (MET Norway, MetAlerts), Finland (FMI, CAP) och
 * Danmark (DMI, bara via MeteoAlarm), gjorda till samma form och översatta
 * till appens språk. Övriga Europa (MeteoAlarm, DWD) i europe.js, med
 * samma tolkning av MeteoAlarm och samma localize. SMHI:s hämtar telefonen själv som förut. Appen har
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

export const LANGS = ["sv", "en", "nb", "da", "fi", "es"];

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
  wind: {
    sv: "Kraftig vind",
    en: "Strong wind",
    nb: "Kraftig vind",
    da: "Kraftig vind",
    fi: "Kova tuuli",
    es: "Viento fuerte",
  },
  rain: {
    sv: "Mycket regn",
    en: "Heavy rain",
    nb: "Mye regn",
    da: "Kraftig regn",
    fi: "Rankkasade",
    es: "Lluvias intensas",
  },
  flood: { sv: "Översvämning", en: "Flooding", nb: "Flom", da: "Oversvømmelse", fi: "Tulva", es: "Inundaciones" },
  snow: {
    sv: "Mycket snö",
    en: "Heavy snow",
    nb: "Mye snø",
    da: "Kraftigt snefald",
    fi: "Runsas lumisade",
    es: "Nevadas intensas",
  },
  blowingSnow: { sv: "Snöfok", en: "Blowing snow", nb: "Snøfokk", da: "Snefygning", fi: "Lumipyry", es: "Ventisca" },
  ice: {
    sv: "Halka",
    en: "Icy roads",
    nb: "Glatte veier",
    da: "Glatte veje",
    fi: "Liukkaus",
    es: "Hielo en la calzada",
  },
  pedestrian: {
    sv: "Halt för fotgängare",
    en: "Slippery for pedestrians",
    nb: "Glatt for fotgjengere",
    da: "Glat for fodgængere",
    fi: "Huono jalankulkusää",
    es: "Aceras resbaladizas",
  },
  traffic: {
    sv: "Dåligt körväder",
    en: "Poor driving conditions",
    nb: "Vanskelige kjøreforhold",
    da: "Vanskelige køreforhold",
    fi: "Huono ajokeli",
    es: "Malas condiciones para conducir",
  },
  thunder: { sv: "Åska", en: "Thunderstorms", nb: "Tordenvær", da: "Tordenvejr", fi: "Ukkonen", es: "Tormentas" },
  fire: {
    sv: "Brandrisk",
    en: "Fire risk",
    nb: "Brannfare",
    da: "Brandfare",
    fi: "Maastopalovaara",
    es: "Riesgo de incendios",
  },
  heat: {
    sv: "Höga temperaturer",
    en: "High temperatures",
    nb: "Høye temperaturer",
    da: "Høje temperaturer",
    fi: "Helle",
    es: "Altas temperaturas",
  },
  cold: {
    sv: "Sträng kyla",
    en: "Severe cold",
    nb: "Sterk kulde",
    da: "Streng kulde",
    fi: "Kova pakkanen",
    es: "Frío intenso",
  },
  stormSurge: {
    sv: "Högt vattenstånd",
    en: "High water levels",
    nb: "Stormflo",
    da: "Forhøjet vandstand",
    fi: "Korkea vedenpinta",
    es: "Nivel del mar elevado",
  },
  avalanche: {
    sv: "Lavinfara",
    en: "Avalanche danger",
    nb: "Snøskredfare",
    da: "Lavinefare",
    fi: "Lumivyöryvaara",
    es: "Peligro de aludes",
  },
  // MeteoAlarms snow-ice: snöfall eller halka, källan säger inte vilket.
  snowIce: {
    sv: "Snö och halka",
    en: "Snow and ice",
    nb: "Snø og glatte veier",
    da: "Sne og glatte veje",
    fi: "Lumi ja liukkaus",
    es: "Nieve y hielo",
  },
  fog: { sv: "Dimma", en: "Fog", nb: "Tåke", da: "Tåge", fi: "Sumu", es: "Niebla" },
  // MeteoAlarms low-temperature: också −4° i Spanien, så inte "Sträng kyla".
  lowTemp: {
    sv: "Låga temperaturer",
    en: "Low temperatures",
    nb: "Lave temperaturer",
    da: "Lave temperaturer",
    fi: "Alhaiset lämpötilat",
    es: "Bajas temperaturas",
  },
  // DWD: frost och snöfall från de lindrigaste ("leichter Frost bis −1 °C",
  // "leichter Schneefall 1–5 cm"), så inte "Sträng kyla" och "Mycket snö".
  frost: { sv: "Frost", en: "Frost", nb: "Frost", da: "Frost", fi: "Pakkanen", es: "Heladas" },
  snowfall: { sv: "Snöfall", en: "Snowfall", nb: "Snøfall", da: "Snefald", fi: "Lumisade", es: "Nevadas" },
  // MeteoAlarms coastal event: höga vågor eller högt vattenstånd vid kusten.
  coastal: {
    sv: "Oväder vid kusten",
    en: "Coastal hazards",
    nb: "Uvær ved kysten",
    da: "Uvejr ved kysten",
    fi: "Vaarallinen sää rannikolla",
    es: "Fenómenos costeros",
  },
};

/** Rubrikerna i texten (koderna som SMHI:s där de finns). */
export const SECTION_TITLES = {
  HAPPENS: {
    sv: "Vad händer?",
    en: "What is happening?",
    nb: "Hva skjer?",
    da: "Hvad sker der?",
    fi: "Mitä tapahtuu?",
    es: "¿Qué está pasando?",
  },
  AFFECT: {
    sv: "Vad kan det leda till?",
    en: "What could it lead to?",
    nb: "Hva kan det føre til?",
    da: "Hvad kan det føre til?",
    fi: "Mitä siitä voi seurata?",
    es: "¿Qué consecuencias puede tener?",
  },
  ADVICE: {
    sv: "Vad ska jag tänka på?",
    en: "What should I think about?",
    nb: "Hva bør jeg tenke på?",
    da: "Hvad skal jeg være opmærksom på?",
    fi: "Mihin kannattaa varautua?",
    es: "¿Qué debo tener en cuenta?",
  },
  // MeteoAlarms krav: originalrubriken, utfärdad, länken och friskrivningen.
  SOURCE: {
    sv: "Om varningen",
    en: "About this warning",
    nb: "Om farevarselet",
    da: "Om varslet",
    fi: "Tietoa varoituksesta",
    es: "Sobre el aviso",
  },
};

/** "Utfärdad 13 nov. 14:05" (dansk tid), före tiden. */
const ISSUED = { sv: "Utfärdad", en: "Issued", nb: "Utstedt", da: "Udsendt", fi: "Annettu", es: "Emitido" };
const LOCALES = { sv: "sv-SE", en: "en-GB", nb: "nb-NO", da: "da-DK", fi: "fi-FI", es: "es-ES" };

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

/** MeteoAlarms awareness_type ("1; Wind"); 11 (unknown) och okända får källans namn. */
export const METEOALARM_TYPES = {
  1: "wind",
  2: "snowIce",
  3: "thunder",
  4: "fog",
  5: "heat",
  6: "lowTemp",
  7: "coastal",
  8: "fire",
  9: "avalanche",
  10: "rain",
  12: "flood",
  13: "flood",
};

/**
 * Danmark: snow-ice (2) är både snöfall och isbark, och DMI:s egna namn
 * ("Kraftigt snefald", "Isslag") säger mer; kylan (6) är DMI:s stränga
 * frost och kusten (7) vattenståndet.
 */
const DK_TYPES = { ...METEOALARM_TYPES, 2: null, 6: "cold", 7: "stormSurge" };

export const LEVELS = { yellow: 1, orange: 2, red: 3 };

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
 * MeteoAlarms JSON för ett land (feeds-<land>; varje varning på landets
 * språk och oftast en-GB) → samma form som parseMet, med områdets koder
 * (codes: EMMA_ID, NUTS eller FIPS, de som [known] känner igen) och/eller
 * ytor (polygons, de länder som skickar dem), när varningen utfärdades
 * (issued), källan och dess tidszon. Gröna ("ingen varning"), avlysta, de
 * som gått ut före [now] och de som en nyare i flödet ersätter hoppas över
 * (flödena har dagar gamla varningar kvar: Österrike 191, 84 gällande).
 * Utan [opts] som förut för Danmark.
 */
export function parseMeteoAlarm(json, opts = {}) {
  const {
    country = "dk",
    known = (code) => DK_AREAS.has(code),
    source = country === "dk" ? "DMI" : null,
    tz = "Europe/Copenhagen",
    // Havsområdena (Irlands, Polens kustzon …): bara för kustvarningar.
    sea = () => false,
    now = 0,
    // Språken som sparas (de andra visas aldrig); null: alla.
    langs = null,
  } = opts;
  const types = country === "dk" ? DK_TYPES : METEOALARM_TYPES;
  const warnings = json.warnings ?? [];
  // Ukraina skickar uppdateringen och den gamla varningen båda två.
  const replaced = new Set();
  for (const { alert: a } of warnings) {
    for (const ref of String(a?.references ?? "").split(/\s+/)) {
      const id = ref.split(",")[1];
      if (id) replaced.add(id);
    }
  }
  // Samma yta i flera varningar (regn och vind för samma region) blir en
  // ring, som packList sedan sparar en gång.
  const shapes = new Map();
  const out = [];
  for (const { alert: a } of warnings) {
    if (!a || a.status !== "Actual" || a.msgType === "Cancel" || replaced.has(a.identifier)) continue;
    let infos = a.info ?? [];
    const first = infos[0];
    if (!first) continue;
    if (Date.parse(first.expires ?? "") < now) continue;
    const params = (info) => Object.fromEntries((info.parameter ?? []).map((p) => [p.valueName, p.value]));
    const p = params(first);
    // "2; yellow; Moderate" (Norge skriver "Yellow").
    const level = LEVELS[String(p.awareness_level ?? "").split(";")[1]?.trim().toLowerCase()];
    if (!level) continue;
    const kind = parseInt(String(p.awareness_type ?? ""), 10);
    // Stormvarningar för sjöfarten gäller havet, även där dess yta går upp
    // på land; kustvarningarna (7: vågorna) gäller stränderna.
    const counts = (code) => known(code) && (kind === 7 || !sea(code));
    const codes = [];
    const polygons = [];
    const areaNames = [];
    // Ytorna har inga koder: havet känns igen på namnet (på engelska om det
    // finns; områdena står i samma ordning på alla språk). Estlands ytor
    // för "Western Gulf of Finland" täcker också kusten på land.
    const english = infos.find((i) => String(i.language ?? "").startsWith("en")) ?? first;
    (first.area ?? []).forEach((area, i) => {
      for (const g of area.geocode ?? []) if (counts(g.value) && !codes.includes(g.value)) codes.push(g.value);
      if (area.areaDesc) areaNames.push(area.areaDesc);
      if (kind !== 7 && SEA_NAME.test(english.area?.[i]?.areaDesc ?? area.areaDesc ?? "")) return;
      // "lat,lon lat,lon …", en sträng eller en lista av dem.
      for (const text of [area.polygon ?? []].flat()) {
        let ring = shapes.get(text);
        if (!ring) {
          ring = thin(fmiRing(String(text)));
          shapes.set(text, ring);
        }
        if (ring.length >= 3) polygons.push([ring]);
      }
    });
    if (!codes.length && !polygons.length) continue;
    if (langs) {
      const kept = infos.filter((i) => langs.some((l) => String(i.language ?? "").startsWith(l)));
      if (kept.length) infos = kept;
    }
    // Områdets namn ur flödet, där en post har en enda känd kod: namnen i
    // MeteoAlarms geocodes är ibland trasiga ("Cordillera Cantnbrica de
    // Le") eller bara landet (Portugal).
    const names = {};
    if (country !== "dk") {
      for (const area of infos[0].area ?? []) {
        const own = (area.geocode ?? []).filter((g) => counts(g.value));
        if (own.length === 1 && area.areaDesc) names[own[0].value] = clean(area.areaDesc);
      }
    }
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
      // Samma varning får nytt identifier när källan uppdaterar den: typen
      // och områdena håller ihop den, som MET:s.
      id: `${country}-${kind || "x"}-${hash((codes.length ? [...codes] : areaNames).sort().join(","))}`,
      source: source ?? (clean(first.senderName ?? "") || country.toUpperCase()),
      level,
      type: types[kind] ?? null,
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
      note: "meteoalarm",
      tz,
      ...(codes.length ? { codes } : {}),
      ...(Object.keys(names).length ? { names } : {}),
      ...(polygons.length ? { polygons, bbox: boxOf(polygons) } : {}),
    });
  }
  return out;
}

/**
 * Havets områden i flödena med ytor: Estlands "Northern Baltic Sea", "Lake
 * Peipus", Ukrainas "Port of Odessa", "Dnieper-Bug estuary". Länens namn
 * ("Tartu county", "Kharkiv oblast") har inga av orden.
 */
const SEA_NAME = /\b(sea|gulf|bay|ports?|harbou?r|estuary|lagoon|strait|channel|waters|lake|offshore|marine)\b/i;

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

/**
 * Ringen utan punkter närmare än ~500 m den förra (som områdena i
 * data/europe-areas.js): Schweiz och Ukrainas ytor har en punkt var 300:e
 * meter, vilket inget avgör på en position avrundad till en kilometer.
 */
export function thin(ring, step = 0.005) {
  if (ring.length < 4) return ring;
  const out = [ring[0]];
  for (let i = 1; i < ring.length - 1; i++) {
    const [x, y] = out[out.length - 1];
    if (Math.abs(ring[i][0] - x) >= step || Math.abs(ring[i][1] - y) >= step) out.push(ring[i]);
  }
  out.push(ring[ring.length - 1]);
  return out;
}

export function tag(xml, name) {
  return new RegExp(`<${name}>([^<]*)</${name}>`).exec(xml)?.[1]?.trim();
}

export function param(info, name) {
  return new RegExp(`<valueName>${name}</valueName>\\s*<value>([^<]*)</value>`).exec(info)?.[1]?.trim();
}

/** XML:s fem tecken (FMI skriver t.ex. &gt; i texterna). */
export function decode(s) {
  return s
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&apos;/g, "'")
    .replace(/&amp;/g, "&");
}

export function clean(s) {
  const t = String(s).trim();
  return t.endsWith(".") ? t.slice(0, -1) : t;
}

/** [[kod, {språk: text}]] utan tomma texter och rubriker utan text. */
export function sections(list) {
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
export function hash(s) {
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
export function boxOf(polygons) {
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

/** Danmarks områdesnamn: hellre landområdet än kusten. */
export function dkAreaName(codes, codesAt) {
  const code = codes.find((c) => codesAt.has(c) && !isCoast(c)) ?? codes.find((c) => codesAt.has(c));
  return DK_AREAS.get(code)?.name ?? null;
}

/**
 * Varningarna i [all] som gäller [lat], [lon] och inte gått ut vid [now],
 * översatta till appens [lang] (källans texter är redan på [src]).
 * Varningar med koder (MeteoAlarm) gäller om någon av dem finns i
 * [codesAt] (områdena vid punkten), de med ytor om punkten ligger i någon;
 * [areaName] ger namnet på platsens område ur koderna.
 */
export function localize(all, lat, lon, now, lang, src, codesAt = null, areaName = dkAreaName) {
  const out = [];
  for (const w of all) {
    const end = Date.parse(w.end ?? "");
    if (end < now) continue;
    let area = pick(w.area, src);
    const byCode = w.codes?.some((c) => codesAt?.has(c));
    if (w.matches) {
      // DWD: svaret gällde redan punkten.
    } else if (byCode) {
      // DMI:s areaDesc är ofta "All areas" och Spaniens en lista på tjugo
      // områden: namnet på platsens område säger mer.
      area = areaName(w.codes, codesAt, w.names) ?? area;
    } else {
      if (!w.polygons) continue;
      const [s, n, west, east] = w.bbox ?? [-90, 90, -180, 180];
      if (lat < s || lat > n || lon < west || lon > east) continue;
      if (!insideAny(w.polygons, lat, lon)) continue;
    }
    // MET:s egna namn ("Kraftige vindkast") när de är på appens språk,
    // annars typen översatt här; okänd typ: källans namn.
    const own = w.source === "MET Norway" && sameLang(src, lang);
    // Danmarks sparade listor från före 2026-11-23 saknar note.
    const note = w.note ?? (w.codes ? "meteoalarm" : null);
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
        ...(note ? [{ code: "SOURCE", title: SECTION_TITLES.SOURCE[lang], text: sourceNote(w, note, lang, src) }] : []),
      ],
    });
  }
  return out;
}

/**
 * Källan sist i varningen: vädertjänstens rubrik oförändrad och när den
 * utfärdades (landets tid). MeteoAlarm kräver också länken och
 * friskrivningen; DWD (GeoNutzV) källan och länken.
 */
function sourceNote(w, note, lang, src) {
  const lines = [];
  const headline = pick(w.headline, src);
  if (headline) lines.push(headline);
  const where = note === "dwd" ? `${w.source}, www.dwd.de` : `${w.source}, www.meteoalarm.org`;
  const ms = Date.parse(w.issued ?? "");
  if (Number.isFinite(ms)) {
    const time = new Intl.DateTimeFormat(LOCALES[lang] ?? "en-GB", {
      day: "numeric",
      month: "short",
      hour: "2-digit",
      minute: "2-digit",
      timeZone: w.tz ?? "Europe/Copenhagen",
    }).format(ms);
    lines.push(`${ISSUED[lang] ?? ISSUED.en} ${time} (${where})`);
  } else {
    lines.push(where);
  }
  if (note === "meteoalarm") lines.push(METEOALARM_DISCLAIMER);
  return lines.join("\n");
}

/** Tiden i UTC ("…Z"): Android läser den utan tidszon (WarningCheck.time). */
function utc(t) {
  const ms = Date.parse(t ?? "");
  return Number.isFinite(ms) ? new Date(ms).toISOString() : null;
}

/**
 * Hämtar och tolkar flödet [id] (feedId). [prev]: {etag, modified, digest}
 * från förra gången, så att källan kan svara 304. MeteoAlarm har varken
 * ETag eller Last-Modified, men samma innehåll är samma bytes (kollat
 * 2026-11-23): där jämförs en SHA-1 av svaret, så att ett oförändrat flöde
 * (Spanien 1,8 MB) inte tolkas om. [feed]: {url, parse(text)} för flöden
 * som inte är Nordens (europe.js). Ger {list, etag, modified, digest},
 * {same: true} om inget ändrats, eller null om källan inte svarar.
 */
export async function fetchFeed(id, net, userAgent, prev, feed = null) {
  const url = feed?.url ?? (id === "fi"
    ? "https://alerts.fmi.fi/cap/feed/atom_en-GB.xml"
    : id === "dk"
    ? "https://feeds.meteoalarm.org/api/v1/warnings/feeds-denmark"
    : `https://api.met.no/weatherapi/metalerts/2.0/current.json?lang=${id.slice(3)}&geographicDomain=land`);
  const headers = { "User-Agent": userAgent };
  if (prev?.etag) headers["If-None-Match"] = prev.etag;
  if (prev?.modified) headers["If-Modified-Since"] = prev.modified;
  const r = await net(url, { headers });
  if (r.status === 304 && prev) return { same: true };
  if (r.status !== 200) return null;
  const meta = { etag: r.headers.get("ETag"), modified: r.headers.get("Last-Modified") };
  if (feed || id === "dk") {
    const bytes = await r.arrayBuffer();
    const digest = hex(await crypto.subtle.digest("SHA-1", bytes));
    if (prev?.digest === digest) return { same: true };
    const text = new TextDecoder().decode(bytes);
    const list = feed ? feed.parse(text) : parseMeteoAlarm(JSON.parse(text), { now: Date.now() });
    return { list, ...meta, digest };
  }
  const list = id === "fi" ? parseFmiWarnings(await r.text()) : parseMet(await r.json(), id.slice(3));
  return { list, ...meta };
}

const hex = (buffer) => [...new Uint8Array(buffer)].map((b) => b.toString(16).padStart(2, "0")).join("");
