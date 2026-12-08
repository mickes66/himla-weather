#!/bin/bash
# Språkkollen: appens skärmbilder (test/screenshot) på alla språk i flera
# textstorlekar, och vilka texter som kapas eller inte får plats.
#
#   scripts/sprakkoll.sh [mapp]                 alla språk, textstorlek 1, 1,15 och 1,3
#   SPRAK="fi da" STORLEK="1.3" scripts/sprakkoll.sh
#
# Bilderna och loggarna hamnar i mappen (annars en ny tillfällig). "Kapas"
# kan vara med flit (en hopfälld text med "Läs mer"); "får inte plats" ska
# rättas.
set -u
cd "$(dirname "$0")/../app" || exit 1
out=${1:-$(mktemp -d -t sprakkoll.XXXX)}
sprak=${SPRAK:-"sv en nb da fi es"}
storlek=${STORLEK:-"1.0 1.15 1.3"}
# Bilderna av appen, inte ikonerna, himlarna och filmerna.
urval='bild (?!appikon|dagikoner|ikoner$|himlar|rörelse|månfaser|årstid|vår lång|film)'

for s in $storlek; do
  for l in $sprak; do
    mkdir -p "$out/$l-$s"
    log="$out/$l-$s.log"
    SCREENSHOT_DIR="$out/$l-$s" SCREENSHOT_LANG=$l SCREENSHOT_SCALE=$s TZ=Europe/Stockholm \
      flutter test test/screenshot/screenshot_test.dart --name "$urval" >"$log" 2>&1
    echo "== $l, textstorlek $s"
    grep -h '^KLIPPT' "$log" | sed -E 's/^KLIPPT \[[a-z]+\] /  kapas: /' | sort -u
    awk '
      /overflowed by/ { match($0, /by [0-9.]+ pixels on the [a-z]+/); o = substr($0, RSTART + 3, RLENGTH - 3) }
      /relevant error-causing widget was/ {
        getline; match($0, /lib\/[^:]+:[0-9]+/)
        if (o != "") print "  får inte plats: " substr($0, RSTART, RLENGTH) " (" o ")"
        o = ""
      }' "$log" | sort -u
    grep -h -o 'bild [^[]*\[E\]' "$log" | sed -E 's/ \[E\]$//; s/^/  fel i: /' | sort -u
  done
done
echo "Bilder och loggar: $out"
