#!/usr/bin/env python3
"""Bygger worker/data/vejvejr-stations.js: Danmarks vägväderstationer
(Vejdirektoratets VejVejr, mätta av DMI) med id, namn och läge, för
Workerns väglag i Danmark (worker/src/roads_dk.js).

Lägena ändras sällan (dataset 1105 "Placements, Road Weather Information
Stations (VejVejr)" uppdaterades senast i oktober 2026), och filen är 2,3
MB XML: att tolka den i Workern vore för tungt. Därför en datafil, byggd
här ibland. Bara stationer som i mätningarna (dataset 1104) har vägbanans
temperatur kommer med, och inte Kastrups banor (namn som "04R 1", "B4").

Källan: Vejdirektoratet, Dataudveksleren, CC BY 4.0. Hämtas med
servicekontot himla-api2; lösenordet tas från VD_PASSWORD i miljön eller
från worker/.dev.vars.

  python3 scripts/vejvejr_stations.py
"""

import json
import os
import re
import sys
import urllib.parse
import urllib.request
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "worker" / "data" / "vejvejr-stations.js"

CLIENT_ID = "facf8649-5654-4f29-9be1-d798ef9b61ef"
TENANT = "f1044067-8c60-4022-98d8-69306c5f7238"
DATASET = "https://distribution.dataudveksler.app.vd.dk/api/dataset/{}/latest/Xml"


def password() -> str:
    if os.environ.get("VD_PASSWORD"):
        return os.environ["VD_PASSWORD"]
    for line in (ROOT / "worker" / ".dev.vars").read_text().splitlines():
        if line.startswith("VD_PASSWORD="):
            value = line.split("=", 1)[1].strip()
            return value[1:-1] if value[:1] in "\"'" and value[-1:] == value[:1] else value
    sys.exit("VD_PASSWORD saknas (miljön eller worker/.dev.vars)")


def token() -> str:
    body = urllib.parse.urlencode(
        {
            "client_id": CLIENT_ID,
            "scope": f"{CLIENT_ID}/.default",
            "client_secret": password(),
            "grant_type": "client_credentials",
        }
    ).encode()
    url = f"https://login.microsoftonline.com/{TENANT}/oauth2/v2.0/token"
    request = urllib.request.Request(url, data=body, headers={"Content-Type": "application/x-www-form-urlencoded"})
    with urllib.request.urlopen(request, timeout=30) as r:
        return json.load(r)["access_token"]


def dataset(number: int, bearer: str) -> str:
    request = urllib.request.Request(
        DATASET.format(number), headers={"Authorization": f"Bearer {bearer}", "User-Agent": "HimlaVader"}
    )
    with urllib.request.urlopen(request, timeout=120) as r:
        return r.read().decode("utf-8")


def stations(placements: str, measurements: str) -> list:
    # Stationer med vägbanans temperatur i mätningarna.
    measured = set()
    for block in measurements.split("<ns5:siteMeasurements>")[1:]:
        m = re.search(r'measurementSiteReference[^>]*id="([^"]+)"', block)
        if m and "<ns13:roadSurfaceTemperature>" in block:
            measured.add(m.group(1))
    out = []
    for block in re.split(r"<ns5:measurementSite ", placements)[1:]:
        sid = re.search(r'id="([^"]+)"', block).group(1)
        name = re.search(r'<ns13:value lang="dk">([^<]*)<', block)
        name = name.group(1).strip() if name else ""
        lat = re.search(r"<ns7:latitude>([^<]+)<", block)
        lon = re.search(r"<ns7:longitude>([^<]+)<", block)
        # Kastrups banor och andra utan riktigt ortnamn.
        if not re.search(r"[A-Za-zÆØÅæøå]{3}", name):
            continue
        if sid not in measured or not lat or not lon:
            continue
        out.append([sid, name, round(float(lat.group(1)), 3), round(float(lon.group(1)), 3)])
    return out


def main() -> None:
    bearer = token()
    found = stations(dataset(1105, bearer), dataset(1104, bearer))
    rows = ",\n".join("  " + json.dumps(s, ensure_ascii=False) for s in found)
    OUT.write_text(
        "// Danmarks vägväderstationer (VejVejr): [id, namn, lat, lon].\n"
        "// Källa: Vejdirektoratet, Dataudveksleren (dataset 1105 och 1104), CC BY 4.0.\n"
        f"// Byggd {date.today().isoformat()} av scripts/vejvejr_stations.py, {len(found)} stationer.\n"
        f"export const VEJVEJR_STATIONS = [\n{rows},\n];\n",
        encoding="utf-8",
    )
    print(f"{OUT.relative_to(ROOT)}: {len(found)} stationer")


if __name__ == "__main__":
    main()
