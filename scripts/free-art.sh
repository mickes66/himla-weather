#!/usr/bin/env bash
# Byter appen till de fria ersättningarna för grafiken (lib/art/free och
# bilderna i app/free-art/) och tar bort Himla Väders egen grafik, som inte
# är fri (LICENSE-ARTWORK). För byggen som bara får innehålla fria filer och
# för den som bygger en egen app av koden. Ändrar arbetskopian: kör på en
# kopia eller committa först.
#
#   scripts/free-art.sh [app-mappen]
set -euo pipefail
app=${1:-"$(dirname "$0")/../app"}
cd "$app"
sed -i "s#^export 'himla/himla.dart';#export 'free/free.dart';#" lib/art/art.dart
grep -q "^export 'free/free.dart';" lib/art/art.dart
rm -rf lib/art/himla
if [ -d free-art ]; then
    cp -r free-art/. .
fi
echo "Fri grafik: lib/art/free och app/free-art/"
