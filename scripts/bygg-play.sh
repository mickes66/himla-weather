#!/usr/bin/env bash
# Bygger Play-versionen: som den offentliga, men utan kaffelänken (Googles
# regler för betalningar), och som App Bundle (.aab), som Play vill ha.
#
#   scripts/bygg-play.sh   → app/build/app/outputs/bundle/release/app-release.aab
set -euo pipefail
. "$(dirname "$0")/server.sh"
cd "$(dirname "$0")/../app"
# versionCode som arm64-APK:n (2000 + byggnumret i pubspec.yaml): en
# App Bundle får annars bara byggnumret (47), och då kan Play aldrig
# uppdatera den som installerat från GitHub eller testarnas mapp (2047), och
# den som byter från Play till en APK kan inte heller uppdatera.
n=$(sed -n 's/^version: *[^+]*+\([0-9]*\).*/\1/p' pubspec.yaml)
flutter build appbundle --release --dart-define=PLAY=true "${SERVER_DEFINE[@]}" --build-number=$((2000 + n))
kolla_server build/app/outputs/bundle/release/app-release.aab 'base/dex/classes*.dex'
echo "Play-versionen: $PWD/build/app/outputs/bundle/release/app-release.aab"
