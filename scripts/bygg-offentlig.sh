#!/usr/bin/env bash
# Bygger den offentliga versionen (GitHub, Obtainium, IzzyOnDroid; F-Droid
# bygger samma kod själva): ingen uppdateringskoll, ingen Feedback, länkarna
# på Om appen och kaffet. Kollar att testarnas adresser inte följt med.
#
#   scripts/bygg-offentlig.sh   → app/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
#   OBS_CHECK=1 scripts/bygg-offentlig.sh   samma plus väderkontrollen (notis kl 10,
#                                            obs_check.dart): BARA för egen telefon
#
# De tre byggena (app/lib/data/links.dart): testarnas (bygg-testversion.sh),
# det offentliga (det här) och Play (bygg-play.sh).
set -euo pipefail
. "$(dirname "$0")/server.sh"
cd "$(dirname "$0")/../app"
# Det egna bygget heter "<version>-dev" (t.ex. 1.9.0-alpha-dev) så att det syns
# på Om appen och i feedbacken; versionCode är densamma.
extra=()
if [ -n "${OBS_CHECK:-}" ]; then
    name=$(sed -n 's/^version: *\([^+]*\).*/\1/p' pubspec.yaml)
    extra=(--dart-define=OBS_CHECK=true --build-name="$name-dev")
fi
flutter build apk --release --split-per-abi "${SERVER_DEFINE[@]}" "${extra[@]}"
apk=build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
kolla_server "$apk" 'classes*.dex'
conf="$HOME/.config/himla/testare.json"
if [ -f "$conf" ]; then
    api=$(sed -n 's/.*"TESTER_UPDATE_API": *"\([^"]*\)".*/\1/p' "$conf")
    if unzip -p "$apk" lib/arm64-v8a/libapp.so | grep -a -F "$api" >/dev/null; then
        echo "FEL: testarnas adress finns i den offentliga APK:n" >&2
        exit 1
    fi
fi
echo "Offentliga APK:n: $PWD/$apk"
