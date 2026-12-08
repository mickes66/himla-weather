#!/usr/bin/env python3
"""
Ritar förhandsbilderna för hemskärmens widgetar (telefonens widgetlista och
sidan Widgetar i appen) ur HTML-mallarna här, med exempelväder, på varje
språk. Texterna ({{now}}, {{rain_in}} …) kommer ur appens strings.xml, samma
ord som widgetarna visar. Ikonerna i ikoner/ är appens egna
(paintWeatherIcon, 288 px). Kräver chromium och python3 med Pillow.

    scripts/widgetbilder/rita.py              alla bilder på alla språk
    scripts/widgetbilder/rita.py large fi     bara de som nämns

Bilderna blir WebP (en tredjedel av PNG:ns storlek): res/drawable-<språk>-nodpi/
för telefonens widgetlista, som följer telefonens språk (engelskan i
drawable-nodpi/, som values/), och assets/widgets/<språk>/ för appen, som
följer appens.
"""
import html
import re
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
APP = HERE.parent.parent / "app"
RES = APP / "android/app/src/main/res"
SIZES = {
    "small": (160, 236),
    "strip": (340, 96),
    "medium": (340, 206),
    "large": (340, 330),
    "days": (340, 236),
}
LANGS = ["sv", "en", "nb", "da", "fi", "es"]
# Exemplet är en onsdag: imorgon, torsdag, fredag. Grundformen, som widgeten.
DAYS = {
    "sv": ("Torsdag", "Fredag"),
    "en": ("Thursday", "Friday"),
    "nb": ("Torsdag", "Fredag"),
    "da": ("Torsdag", "Fredag"),
    "fi": ("Torstai", "Perjantai"),
    "es": ("Jueves", "Viernes"),
}
QUALITY = 90


def strings(lang):
    path = RES / ("values" if lang == "en" else f"values-{lang}") / "strings.xml"
    found = re.findall(r'<string name="([^"]+)">([^<]*)</string>', path.read_text())
    return {k: html.unescape(v).replace("\\'", "'").replace('\\"', '"') for k, v in found}


def texts(lang):
    s = strings(lang)

    def fmt(template, *args):
        for i, a in enumerate(args, 1):
            template = re.sub(rf"%{i}\$[sd]", str(a), template)
        return template

    def mm(x):
        return f"{x} mm" if lang == "en" else f"{x} mm".replace(".", ",")

    thu, fri = DAYS[lang]
    return {
        "partly": s["look_partly"],
        "rain_in": fmt(s["wl_in"], s["wl_rain"], 20),
        # När "Regn om 20 min" inte får plats (Liten på finska): timraden
        # visar regn från kl. 21.
        "rain_at": fmt(s["wl_at_hour"], s["wl_rain"], fmt(s["clock_hour"], 21)),
        "now": s["now"],
        "yellow": s["warning_yellow"],
        "tomorrow": s["tomorrow"],
        "thu": thu,
        "fri": fri,
        "mm04": mm(0.4),
        "mm12": mm(1.2),
        "mm06": mm(0.6),
    }


def draw(kind, lang, tmp):
    page = (HERE / f"{kind}.html").read_text()
    for key, value in texts(lang).items():
        page = page.replace("{{" + key + "}}", html.escape(value))
    left = re.findall(r"\{\{\w+\}\}", page)
    if left:
        sys.exit(f"{kind}.html: okänd text {left}")
    # Mallen läses från en tillfällig fil; typsnitt och ikoner relativt mappen här.
    page = page.replace("<head>", f'<head><base href="{HERE.as_uri()}/">', 1)
    src = tmp / f"{kind}-{lang}.html"
    shot = tmp / f"{kind}-{lang}.png"
    src.write_text(page)
    w, h = SIZES[kind]
    subprocess.run(
        [
            "chromium", "--headless=new", "--disable-gpu", "--allow-file-access-from-files",
            "--hide-scrollbars", "--default-background-color=00000000",
            "--force-device-scale-factor=3", f"--window-size={w},{h}",
            "--virtual-time-budget=2000", f"--screenshot={shot}", src.as_uri(),
        ],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    im = Image.open(shot)
    im = im.resize((im.width * 2 // 3, im.height * 2 // 3), Image.LANCZOS)
    android = RES / ("drawable-nodpi" if lang == "en" else f"drawable-{lang}-nodpi")
    flutter = APP / "assets/widgets" / lang
    for out in (android / f"widget_preview_{kind}.webp", flutter / f"{kind}.webp"):
        out.parent.mkdir(exist_ok=True)
        im.save(out, "WEBP", quality=QUALITY, method=6)


def main():
    kinds = [a for a in sys.argv[1:] if a in SIZES] or list(SIZES)
    langs = [a for a in sys.argv[1:] if a in LANGS] or LANGS
    with tempfile.TemporaryDirectory() as tmp:
        for lang in langs:
            for kind in kinds:
                draw(kind, lang, Path(tmp))
                print(lang, kind)
    print("klart")


if __name__ == "__main__":
    main()
