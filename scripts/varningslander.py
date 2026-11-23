#!/usr/bin/env python3
"""Norges, Finlands, Danmarks och Sveriges konturer för vädervarningarna, till appen och notiserna.

Appen frågar Workern om varningarna när platsen ligger i Norge, Finland
eller Danmark eller nära gränsen, och sedan 2.0.0 överallt utanför
Sverige (resten av Europa, MeteoAlarm); i Sverige i övrigt bara SMHI (se
warningCountriesAt och askWorker i app/lib/data/warnings.dart och
WarningCheck.kt). Konturerna är Natural Earths (public domain, 1:50 miljoner),
förenklade till ~8 km och utan öar som ligger nära fastlandet; appen lägger
30 km runt dem, så felet i förenklingen täcks.

Skriver:
  app/lib/data/warning_outlines.dart
  app/android/app/src/main/kotlin/com/himlaweather/app/WarningOutlines.kt

Användning: scripts/varningslander.py [ne_50m_admin_0_countries.geojson]
(utan fil hämtas den från Natural Earths GitHub, ~3 MB).
"""
import json
import math
import sys
import urllib.request
from pathlib import Path

URL = ("https://raw.githubusercontent.com/nvkelso/natural-earth-vector/"
       "master/geojson/ne_50m_admin_0_countries.geojson")
COUNTRIES = {"Norway": "no", "Finland": "fi", "Aland": "fi", "Denmark": "dk", "Sweden": "se"}
ROOT = Path(__file__).resolve().parent.parent


def seg_km(p, a, b):
    """Avståndet (km) från p till sträckan a–b, [lon, lat], plant nära p."""
    k = math.cos(math.radians(p[1])) * 111.2
    ax, ay = (a[0] - p[0]) * k, (a[1] - p[1]) * 111.2
    bx, by = (b[0] - p[0]) * k, (b[1] - p[1]) * 111.2
    dx, dy = bx - ax, by - ay
    length = dx * dx + dy * dy
    t = 0 if length == 0 else max(0, min(1, -(ax * dx + ay * dy) / length))
    return math.hypot(ax + t * dx, ay + t * dy)


def ring_km(p, ring):
    return min(seg_km(p, ring[i], ring[i + 1]) for i in range(len(ring) - 1))


def simplify(pts, km):
    """Douglas–Peucker med toleransen i km."""
    if len(pts) < 3:
        return pts
    a, b = pts[0], pts[-1]
    i, far = max(((i, seg_km(p, a, b)) for i, p in enumerate(pts[1:-1], 1)),
                 key=lambda t: t[1])
    if far > km:
        return simplify(pts[:i + 1], km)[:-1] + simplify(pts[i:], km)
    return [a, b]


def outline(polygons):
    """Ytterringarna, förenklade; öar inom 25 km från en tagen ring hoppas över."""
    rings = []
    for poly in polygons:
        for km in (8, 4, 2, 1):
            ring = simplify(poly[0], km)
            if len(ring) >= 4:
                break
        rings.append(ring)
    kept = []
    for ring in sorted(rings, key=len, reverse=True):
        if kept and all(min(ring_km(q, k) for k in kept) < 25 for q in ring):
            continue
        kept.append(ring)
    return [[[round(float(x), 2), round(float(y), 2)] for x, y in r] for r in kept]


def main():
    if len(sys.argv) > 1:
        data = json.loads(Path(sys.argv[1]).read_text())
    else:
        req = urllib.request.Request(URL, headers={"User-Agent": "HimlaVader-script"})
        with urllib.request.urlopen(req, timeout=60) as r:
            data = json.load(r)
    shapes = {"no": [], "fi": [], "dk": [], "se": []}
    for f in data["features"]:
        code = COUNTRIES.get(f["properties"]["ADMIN"])
        if not code:
            continue
        g = f["geometry"]
        shapes[code] += g["coordinates"] if g["type"] == "MultiPolygon" else [g["coordinates"]]
    out = {c: outline(p) for c, p in shapes.items()}
    sweden = out.pop("se")

    def rings(c, lang, indent=""):
        rs = sweden if c == "se" else out[c]
        if lang == "dart":
            return "\n".join(
                indent + "    [" + ", ".join(f"[{x}, {y}]" for x, y in r) + "],"
                for r in rs)
        return ",\n".join(
            indent + "        doubleArrayOf(" + ", ".join(f"{x}, {y}" for x, y in r) + ")"
            for r in rs)

    head = ("Genererad av scripts/varningslander.py (Natural Earth, public domain):\n"
            "ändra inte för hand.")
    dart = ("/// " + head.replace("\n", "\n/// ") + "\n"
            "/// Norges, Finlands och Danmarks konturer, ringar med [lon, lat].\n"
            "const warningOutlines = <String, List<List<List<double>>>>{\n"
            + "".join(f"  '{c}': [\n{rings(c, 'dart')}\n  ],\n" for c in out)
            + "};\n\n"
            "/// Sveriges kontur, ringar med [lon, lat].\n"
            "const swedenOutline = <List<List<double>>>[\n"
            + rings("se", "dart", "") + "\n];\n")
    kotlin = ("package com.himlaweather.app\n\n"
              "/**\n * " + head.replace("\n", "\n * ") + "\n"
              " * Norges, Finlands och Danmarks konturer (all) och Sveriges (sweden):\n"
              " * ringar som lon, lat, lon, lat …\n */\n"
              "object WarningOutlines {\n"
              "    val all: Map<String, List<DoubleArray>> = mapOf(\n"
              + ",\n".join(f'        "{c}" to listOf(\n{rings(c, "kotlin")},\n        )' for c in out)
              + ",\n    )\n\n"
              "    val sweden: List<DoubleArray> = listOf(\n"
              + rings("se", "kotlin") + ",\n    )\n}\n")
    (ROOT / "app/lib/data/warning_outlines.dart").write_text(dart)
    (ROOT / "app/android/app/src/main/kotlin/com/himlaweather/app/WarningOutlines.kt").write_text(kotlin)
    for c, r in [*out.items(), ("se", sweden)]:
        print(f"{c}: {len(r)} ringar, {sum(map(len, r))} punkter")


if __name__ == "__main__":
    main()
