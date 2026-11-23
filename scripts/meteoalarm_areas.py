#!/usr/bin/env python3
"""Bygger worker/data/europe-areas.js: varningsområdena i Europa (utom
Norden) för Workerns MeteoAlarm-varningar, och landsgränserna för länderna
vars varningar har egna ytor (eller kommer från DWD).

MeteoAlarms flöden anger oftast bara områdets kod. Ytorna kommer ur:
  - MeteoAlarms geocodes.json (EMMA_ID), som i NiklasJordan/meteoalarm
    (MIT; samma fil som Danmarks områden, se worker/data/NOTICE.md),
  - Eurostat GISCO, NUTS 1:1M (2013 för Frankrike och Ungern, vars flöden
    har de gamla koderna; 2024 för övriga) och länderna 1:1M 2020.
    © EuroGeographics för de administrativa gränserna.

Ytorna förenklas till ~500 m och sparas som heltal (tusendels grader).
Varje land är en egen JSON-sträng i modulen, så att Workern tolkar bara
landet där punkten ligger.

Källfilerna hämtas för hand till en mapp (se README i worker/data):
  geocodes.json
  nuts/NUTS_RG_01M_{2013,2024}_4326_LEVL_{2,3}.geojson
  nuts/CNTR_RG_01M_2020_4326.geojson

  uv run --with shapely scripts/meteoalarm_areas.py <mapp>
"""

import json
import re
import sys
from pathlib import Path

from shapely.geometry import shape
from shapely.geometry.polygon import orient

# Förenklingen i grader (~500 m), och för landsgränserna (~1 km).
AREA_TOLERANCE = 0.005
OUTLINE_TOLERANCE = 0.01

# Bara Europa: Frankrikes NUTS har utomeuropeiska departement (Guadeloupe
# …) som inga flöden här gäller. Kanarieöarna och Azorerna ryms.
EUROPE = (27.0, 72.0, -32.0, 46.0)  # syd, nord, väst, öst

# Landets områden: (källa, land i källan, år, nivå). Flödenas koder
# kontrollerade mot källorna 2026-11-23.
AREA_COUNTRIES = {
    "at": [("emma", "AT")],
    "ba": [("emma", "BA")],
    # Regionerna (NUTS2) och Bryssel/kusten (BE004, BE801).
    "be": [("nuts", "BE", 2024, 2), ("emma", "BE")],
    "bg": [("nuts", "BG", 2024, 3)],
    "cy": [("emma", "CY")],
    "es": [("emma", "ES")],
    "fr": [("nuts", "FR", 2013, 3)],
    "gr": [("emma", "GR")],
    # Flödets egna koder (HR011 …) saknas i geocodes, men NUTS3 står bredvid;
    # kustområdena (HR801 …) har EMMA_ID.
    "hr": [("nuts", "HR", 2024, 3), ("emma-coast", "HR")],
    "hu": [("nuts", "HU", 2013, 2)],
    # Länen har FIPS-koder i flödet (EI01 …), se IRELAND_FIPS.
    "ie": [("emma", "IE")],
    "is": [("emma", "IS")],
    "it": [("emma", "IT")],
    "lt": [("emma", "LT")],
    "lv": [("emma", "LV")],
    # MD038–MD043 saknas i geocodes: Workern tar närmaste område.
    "md": [("emma", "MD")],
    "me": [("emma", "ME")],
    "mk": [("nuts", "MK", 2024, 3)],
    "mt": [("emma", "MT")],
    "pl": [("emma", "PL")],
    "pt": [("emma", "PT")],
    "ro": [("nuts", "RO", 2024, 3)],
    "rs": [("emma", "RS")],
    "sk": [("emma", "SK")],
}

# Länder vars flöden har egna ytor (eller DWD:s, Schweiz Atom-flöde):
# bara landsgränsen behövs, för att veta vilket flöde som ska frågas.
# GISCO skriver Storbritannien UK.
OUTLINE_COUNTRIES = {
    "de": "DE",
    "ch": "CH",
    "uk": "UK",
    "ua": "UA",
    "ee": "EE",
    "lu": "LU",
    "nl": "NL",
    "si": "SI",
}

# Länderna vars EMMA_ID XX8nn är havsområden (Rigabukten, Irländska sjön,
# Polens kustzon …): Workern räknar dem bara för kustvarningar (typ 7, som
# AEMET:s vågor). Inte Österrike (AT801 … är distrikt) eller Belgien (BE801
# är kusten på land).
SEA_COUNTRIES = {"ee", "es", "hr", "ie", "lt", "lv", "pl"}

# Irlands län: FIPS 10-4 (flödet) → namnet i geocodes ("County Carlow").
IRELAND_FIPS = {
    "EI01": "Carlow", "EI02": "Cavan", "EI03": "Clare", "EI04": "Cork",
    "EI06": "Donegal", "EI07": "Dublin", "EI10": "Galway", "EI11": "Kerry",
    "EI12": "Kildare", "EI13": "Kilkenny", "EI14": "Leitrim", "EI15": "Laois",
    "EI16": "Limerick", "EI18": "Longford", "EI19": "Louth", "EI20": "Mayo",
    "EI21": "Meath", "EI22": "Monaghan", "EI23": "Offaly", "EI24": "Roscommon",
    "EI25": "Sligo", "EI26": "Tipperary", "EI27": "Waterford", "EI29": "Westmeath",
    "EI30": "Wexford", "EI31": "Wicklow",
}


def in_europe(geom):
    w, s, e, n = geom.bounds
    return s >= EUROPE[0] and n <= EUROPE[1] and w >= EUROPE[2] and e <= EUROPE[3]


def polygons(geom, tolerance):
    """Ytan förenklad → lista av polygoner, varje en lista av platta ringar
    [lon, lat, lon, lat …] i tusendels grader; den första är ytterkanten."""
    simple = geom.simplify(tolerance, preserve_topology=True)
    parts = list(simple.geoms) if simple.geom_type == "MultiPolygon" else [simple]
    out = []
    for p in parts:
        if p.is_empty or p.geom_type != "Polygon" or not in_europe(p):
            continue
        p = orient(p)
        rings = [p.exterior, *p.interiors]
        flat = []
        for r in rings:
            pts = []
            last = None
            for x, y in r.coords:
                q = (round(x * 1000), round(y * 1000))
                if q != last:
                    pts.extend(q)
                    last = q
            if len(pts) >= 8:  # minst fyra punkter (den första igen sist)
                flat.append(pts)
        if flat and len(flat[0]) >= 8:
            out.append(flat)
    return out


def bbox(polys):
    xs = [v for p in polys for v in p[0][0::2]]
    ys = [v for p in polys for v in p[0][1::2]]
    return [min(ys), max(ys), min(xs), max(xs)]  # syd, nord, väst, öst


def main(src):
    src = Path(src)
    geo = json.loads((src / "geocodes.json").read_text())["features"]
    nuts = {}

    def nuts_features(year, level):
        key = (year, level)
        if key not in nuts:
            path = src / "nuts" / f"NUTS_RG_01M_{year}_4326_LEVL_{level}.geojson"
            nuts[key] = json.loads(path.read_text())["features"]
        return nuts[key]

    areas_js = {}
    for cc, kinds in AREA_COUNTRIES.items():
        areas = {}
        for kind in kinds:
            if kind[0] in ("emma", "emma-coast"):
                for f in geo:
                    p = f["properties"]
                    if p.get("country") != kind[1]:
                        continue
                    # Kroatien: bara kustområdena (HR8xx), se ovan.
                    if kind[0] == "emma-coast" and not p["code"][2:].startswith("8"):
                        continue
                    polys = polygons(shape(f["geometry"]), AREA_TOLERANCE)
                    if polys:
                        areas[p["code"]] = [p.get("name") or p["code"], polys]
            else:
                _, country, year, level = kind
                for f in nuts_features(year, level):
                    p = f["properties"]
                    if p["CNTR_CODE"] != country:
                        continue
                    polys = polygons(shape(f["geometry"]), AREA_TOLERANCE)
                    if polys:
                        areas[p["NUTS_ID"]] = [p.get("NAME_LATN") or p["NUTS_ID"], polys]
        alias = {}
        if cc == "ie":
            by_name = {v[0]: k for k, v in areas.items()}
            for fips, county in IRELAND_FIPS.items():
                alias[fips] = by_name[f"County {county}"]
        sea = sorted(c for c in areas if cc in SEA_COUNTRIES and re.fullmatch(r"[A-Z]{2}8\d\d", c))
        box = bbox([p for _, polys in areas.values() for p in polys])
        areas_js[cc] = {"box": box, "alias": alias, "sea": sea, "areas": areas}
        print(f"{cc}: {len(areas)} områden, {len(json.dumps(areas, separators=(',', ':'))) // 1024} kB", file=sys.stderr)

    cntr = json.loads((src / "nuts" / "CNTR_RG_01M_2020_4326.geojson").read_text())["features"]
    outlines_js = {}
    for cc, gisco in OUTLINE_COUNTRIES.items():
        f = next(f for f in cntr if f["properties"]["CNTR_ID"] == gisco)
        polys = polygons(shape(f["geometry"]), OUTLINE_TOLERANCE)
        outlines_js[cc] = {"box": bbox(polys), "polygons": polys}
        print(f"{cc} (gräns): {len(json.dumps(polys, separators=(',', ':'))) // 1024} kB", file=sys.stderr)

    out = Path(__file__).resolve().parent.parent / "worker" / "data" / "europe-areas.js"
    lines = [
        "// Genererad av scripts/meteoalarm_areas.py: ändra inte för hand.",
        "// Ytorna: MeteoAlarms geocodes.json (MIT, se NOTICE.md) och Eurostat GISCO,",
        "// © EuroGeographics för de administrativa gränserna.",
        "// Varje land som JSON-sträng: Workern tolkar bara landet där punkten ligger.",
        "// Koordinaterna i tusendels grader, ringarna platta: [lon, lat, lon, lat …].",
        "",
        "/** Land → {box: [syd, nord, väst, öst], json: '{\"alias\": {…}, \"sea\": [koder], \"areas\": {kod: [namn, ytor]}}'}. */",
        "export const AREAS = {",
    ]
    for cc, a in areas_js.items():
        payload = json.dumps({"alias": a["alias"], "sea": a["sea"], "areas": a["areas"]}, separators=(",", ":"), ensure_ascii=False)
        lines.append(f"  {cc}: {{ box: {json.dumps(a['box'])}, json: {json.dumps(payload, ensure_ascii=False)} }},")
    lines += [
        "};",
        "",
        "/** Land → {box, json: '[ytor]'}: landsgränsen (GISCO, ~1 km). */",
        "export const OUTLINES = {",
    ]
    for cc, o in outlines_js.items():
        payload = json.dumps(o["polygons"], separators=(",", ":"))
        lines.append(f"  {cc}: {{ box: {json.dumps(o['box'])}, json: {json.dumps(payload)} }},")
    lines += ["};", ""]
    out.write_text("\n".join(lines))
    print(f"{out}: {out.stat().st_size // 1024} kB", file=sys.stderr)


if __name__ == "__main__":
    main(sys.argv[1])
