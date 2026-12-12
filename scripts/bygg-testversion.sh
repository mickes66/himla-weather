#!/usr/bin/env bash
# Bygger testarnas version: som release-APK:n, men med adresserna till
# testarnas mapp (~/.config/himla/testare.json, utanför förrådet), så att
# appen säger "Ny version finns". Bygget utan dem (GitHub, F-Droid, Play)
# letar aldrig efter nya versioner (app/lib/data/app_update.dart).
# Lägg sedan upp den med scripts/testversion.sh. De tre byggena: se
# app/lib/data/links.dart (testarnas, bygg-offentlig.sh, bygg-play.sh).
#
#   scripts/bygg-testversion.sh   → app/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
set -euo pipefail
. "$(dirname "$0")/server.sh"
cd "$(dirname "$0")/../app"
conf="$HOME/.config/himla/testare.json"
[ -f "$conf" ] || { echo "Saknar $conf (TESTER_UPDATE_URL och TESTER_UPDATE_API)" >&2; exit 1; }
flutter build apk --release --split-per-abi --dart-define-from-file="$conf" "${SERVER_DEFINE[@]}"
kolla_server build/app/outputs/flutter-apk/app-arm64-v8a-release.apk 'classes*.dex'
echo "Testarnas APK: $PWD/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk"
