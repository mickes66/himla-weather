#!/usr/bin/env python3
"""Sorterar in appikonen från bildtestet på plats i appen.

    cd app && SCREENSHOT_DIR=<mapp> flutter test test/screenshot/screenshot_test.dart \\
        --plain-name "bild appikon export"
    python3 -I scripts/appikon.py <mapp>/appikon

Android: bakgrunds- och förgrundslager (108 dp) per täthet, en enfärgad
variant för telefonens temaikoner (bara konturerna och ansiktet, ur
förgrunden) och den gamla ikonen (48 dp); den mörka ikonen (N4) får egen
himmel och gammal ikon (ic_launcher_*_dark), förgrunden är densamma. iPhone: alla storlekar ur
Contents.json, utan genomskinlighet (App Store kräver det). Dessutom ikonen
på sidan Om appen (app/assets/om-appen.png) och README:ns rubrik, en för
ljust och en för mörkt tema (docs/readme-heading-*.png).
"""
import json
import sys
from pathlib import Path

from PIL import Image

APP = Path(__file__).resolve().parent.parent / "app"
ROOT = Path(__file__).resolve().parent.parent
RES = APP / "android/app/src/main/res"
IOS = APP / "ios/Runner/Assets.xcassets/AppIcon.appiconset"


def monochrome(fg: Image.Image) -> Image.Image:
    """Bara det mörka (konturer, ögon, mun) blir kvar; färgerna försvinner."""
    out = Image.new("RGBA", fg.size, (255, 255, 255, 0))
    src, dst = fg.load(), out.load()
    for y in range(fg.height):
        for x in range(fg.width):
            r, g, b, a = src[x, y]
            lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255
            # Bara konturens mörkblå (lum ~0,38); droppens blå (~0,5) inte.
            dark = max(0.0, min(1.0, (0.48 - lum) * 9))
            dst[x, y] = (255, 255, 255, round(a * dark))
    # Ingen kontur (de fria, platta ikonerna, lib/art/free): hela formen.
    if out.getchannel("A").getbbox() is None:
        out = Image.new("RGBA", fg.size, (255, 255, 255, 0))
        out.putalpha(fg.getchannel("A"))
    return out


def main():
    src = Path(sys.argv[1])
    for dpi in ["mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi"]:
        folder = RES / f"mipmap-{dpi}"
        Image.open(src / f"bg-{dpi}.png").convert("RGB").save(folder / "ic_launcher_background.png")
        fg = Image.open(src / f"fg-{dpi}.png").convert("RGBA")
        fg.save(folder / "ic_launcher_foreground.png")
        monochrome(fg).save(folder / "ic_launcher_monochrome.png")
        Image.open(src / f"legacy-{dpi}.png").save(folder / "ic_launcher.png")
        # Mörka ikonen (Inställningar → Appikon): egen himmel, samma förgrund.
        Image.open(src / f"bg-dark-{dpi}.png").convert("RGB").save(folder / "ic_launcher_background_dark.png")
        Image.open(src / f"legacy-dark-{dpi}.png").save(folder / "ic_launcher_dark.png")
    contents = json.loads((IOS / "Contents.json").read_text())
    for image in contents["images"]:
        size = float(image["size"].split("x")[0])
        px = round(size * int(image["scale"].rstrip("x")))
        Image.open(src / f"ios-{px}.png").convert("RGB").save(IOS / image["filename"])
    Image.open(src / "om-appen.png").save(APP / "assets/om-appen.png")
    (ROOT / "docs").mkdir(exist_ok=True)
    for scheme in ["light", "dark"]:
        Image.open(src / f"readme-{scheme}.png").save(ROOT / f"docs/readme-heading-{scheme}.png")
    print("klart")


if __name__ == "__main__":
    main()
