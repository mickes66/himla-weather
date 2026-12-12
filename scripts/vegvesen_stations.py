#!/usr/bin/env python3
"""Bygger worker/data/vegvesen-stations.js: Norges vägväderstationer
(Statens vegvesen) med id, namn och läge, för Workerns väglag i Norge
(worker/src/roads_no.js).

Stationstabellen (DATEX II v3.1, GetMeasurementWeatherSiteTable) är 3,4 MB
XML och ändras sällan: att tolka den i Workern vore för tungt. Därför en
datafil, byggd här ibland. Bara stationer som i mätningarna
(GetMeasuredWeatherData) har vägbanans temperatur kommer med.

Källan: Statens vegvesen, DATEX, under Norsk lisens for offentlige data
(NLOD). Användarnamn och lösenord tas från NPRA_USER och NPRA_PASSWORD i
miljön eller från worker/.dev.vars.

  python3 scripts/vegvesen_stations.py
  python3 scripts/vegvesen_stations.py tabell.xml matningar.xml   (sparade svar)
"""

import base64
import json
import os
import re
import sys
import urllib.request
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "worker" / "data" / "vegvesen-stations.js"
BASE = "https://datex-server-get-v3-1.atlas.vegvesen.no/datexapi/{}/pullsnapshotdata"


def secret(name: str) -> str:
    if os.environ.get(name):
        return os.environ[name]
    for line in (ROOT / "worker" / ".dev.vars").read_text().splitlines():
        if line.startswith(name + "="):
            value = line.split("=", 1)[1].strip()
            return value[1:-1] if value[:1] in "\"'" and value[-1:] == value[:1] else value
    sys.exit(f"{name} saknas (miljön eller worker/.dev.vars)")


def publication(name: str) -> str:
    login = base64.b64encode(f"{secret('NPRA_USER')}:{secret('NPRA_PASSWORD')}".encode()).decode()
    request = urllib.request.Request(
        BASE.format(name), headers={"Authorization": f"Basic {login}", "User-Agent": "HimlaVader"}
    )
    with urllib.request.urlopen(request, timeout=120) as r:
        return r.read().decode("utf-8")


def stations(table: str, measurements: str) -> list:
    # Stationer med vägbanans temperatur i mätningarna.
    measured = set()
    for block in re.split(r"<(?:\w+:)?siteMeasurements>", measurements)[1:]:
        m = re.search(r'measurementSiteReference[^>]*id="([^"]+)"', block)
        if m and re.search(r"<(?:\w+:)?roadSurfaceTemperature>", block):
            measured.add(m.group(1))
    out = []
    for block in re.split(r"<(?:\w+:)?measurementSite ", table)[1:]:
        sid = re.search(r'id="([^"]+)"', block).group(1)
        name = re.search(r'<(?:\w+:)?measurementSiteName>.*?<(?:\w+:)?value lang="[^"]*">([^<]*)<', block)
        # "IoT" i slutet säger vilken sorts givare det är, inte var.
        name = re.sub(r"\s+IoT$", "", name.group(1).strip()) if name else ""
        lat = re.search(r"<(?:\w+:)?latitude>([^<]+)<", block)
        lon = re.search(r"<(?:\w+:)?longitude>([^<]+)<", block)
        if sid not in measured or not name or not lat or not lon:
            continue
        out.append([sid, name, round(float(lat.group(1)), 3), round(float(lon.group(1)), 3)])
    return sorted(out, key=lambda s: int(s[0]) if s[0].isdigit() else s[0])


def main() -> None:
    # Med två filnamn: tolka sparade svar (tabellen, mätningarna) i stället för att hämta.
    if len(sys.argv) == 3:
        table, measurements = (Path(a).read_text(encoding="utf-8") for a in sys.argv[1:])
    else:
        table, measurements = publication("GetMeasurementWeatherSiteTable"), publication("GetMeasuredWeatherData")
    found = stations(table, measurements)
    rows = ",\n".join("  " + json.dumps(s, ensure_ascii=False) for s in found)
    OUT.write_text(
        "// Norges vägväderstationer (Statens vegvesen): [id, namn, lat, lon].\n"
        "// Källa: Statens vegvesen, DATEX (stationstabellen och mätningarna), NLOD.\n"
        f"// Byggd {date.today().isoformat()} av scripts/vegvesen_stations.py, {len(found)} stationer.\n"
        f"export const VEGVESEN_STATIONS = [\n{rows},\n];\n",
        encoding="utf-8",
    )
    print(f"{OUT.relative_to(ROOT)}: {len(found)} stationer")


if __name__ == "__main__":
    main()
