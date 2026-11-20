#!/usr/bin/env bash
# Bygger Play-versionen: som den offentliga, men utan kaffelänken (Googles
# regler för betalningar), och som App Bundle (.aab), som Play vill ha.
#
#   scripts/bygg-play.sh   → app/build/app/outputs/bundle/release/app-release.aab
set -euo pipefail
cd "$(dirname "$0")/../app"
flutter build appbundle --release --dart-define=PLAY=true
echo "Play-versionen: $PWD/build/app/outputs/bundle/release/app-release.aab"
