#!/bin/sh
# tools/card.sh <client dir> <out.png>: the 1200x630 picture a link shows when it's shared, from the tagline and the theme.
# Needs Chrome or Chromium on this machine; exits 1 quietly without it (the site is fine without a card).
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
src=$1; out=$2
chrome=
for c in "${CHROME:-}" google-chrome chromium chromium-browser chrome; do
    [ -n "$c" ] && command -v "$c" >/dev/null 2>&1 && { chrome=$c; break; }
done
[ -n "$chrome" ] || exit 1
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
awk -f "$here/tools/render.awk" -v conf="$src/site.conf" -v tpl="$here/template/card.html" -v themes="$here/template/themes" -v year=0 > "$tmp/card.html"
flags="--headless --disable-gpu --hide-scrollbars --window-size=1200,630 --force-device-scale-factor=1"
[ "$(id -u)" = 0 ] && flags="$flags --no-sandbox"
# shellcheck disable=SC2086
"$chrome" $flags --screenshot="$tmp/card.png" "file://$tmp/card.html" >/dev/null 2>&1
[ -s "$tmp/card.png" ] && cp "$tmp/card.png" "$out"
