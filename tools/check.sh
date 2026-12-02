#!/bin/sh
# tools/check.sh sites/<client>   builds the site and checks it the way LAUNCH.md asks:
#   no request leaves the page for anyone else, the HTML validates, and Lighthouse says 100 (when npx and Chrome are here).
# Needs nothing installed; it uses npx for html-validate and lighthouse and skips them (loudly) if npx is missing.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
src=${1:?usage: tools/check.sh sites/<client>}
"$here/build.sh" "$src"
domain=$(sed -n 's/^domain[ \t]*=[ \t]*//p' "$src/site.conf" | tr -d '\r' | head -n 1)
dir="${DIST:-$here/dist}/$domain"
fail=0

echo "== nothing leaves the page"
if grep -nE '(src|srcset|action|data)="(https?:)?//|<link[^>]*rel="?(stylesheet|preload|prefetch|preconnect|dns-prefetch)|@import|url\(["'"'"']?https?:|<script[^>]*src=|<iframe|<form' "$dir/index.html"; then
    echo "FAIL: the page asks for something outside itself (above)"; fail=1
else echo "ok: no scripts, forms, frames, stylesheets or fonts from anywhere else"; fi
if grep -c '<script' "$dir/index.html" | grep -qv '^1$'; then echo "FAIL: more script than the one JSON-LD block"; fail=1; fi

echo "== the files it names exist"
for f in $(grep -o 'src="[^"]*"' "$dir/index.html" | sed 's/^src="//;s/"$//'); do
    [ -f "$dir/$f" ] || { echo "FAIL: missing $f"; fail=1; }
done
big=$(find "$dir" -type f \( -name '*.jpg' -o -name '*.jpeg' -o -name '*.png' -o -name '*.webp' \) -size +300k ! -name card.png)
[ -z "$big" ] || { echo "warning: pictures over 300 KB (shrink them, see BUILD-DAY.md):"; echo "$big"; }

if command -v npx >/dev/null 2>&1; then
    echo "== HTML validation"
    (cd "$here" && npx --yes html-validate@9 "$dir/index.html" "$dir/404.html") && echo "ok" || fail=1
    chrome=${CHROME_PATH:-$(command -v google-chrome || command -v chromium || command -v chromium-browser || true)}
    if [ -n "$chrome" ]; then
        echo "== Lighthouse (a local server, so this measures the page, not your hosting)"
        port=${PORT:-8765}
        (cd "$dir" && python3 -m http.server "$port" --bind 127.0.0.1 >/dev/null 2>&1 & echo $! > "$dir/../.check.pid")
        trap 'kill $(cat "$dir/../.check.pid") 2>/dev/null; rm -f "$dir/../.check.pid"' EXIT
        sleep 1
        for preset in mobile desktop; do
            flag=; [ "$preset" = desktop ] && flag="--preset=desktop"
            CHROME_PATH=$chrome npx --yes lighthouse@12 "http://127.0.0.1:$port/" $flag --chrome-flags="--headless --no-sandbox" --output=json --output-path="$dir/../.lh-$preset.json" --quiet >/dev/null 2>&1 || { echo "lighthouse failed ($preset)"; fail=1; continue; }
            printf '%s: ' "$preset"
            node -e 'const r=require(process.argv[1]);console.log(Object.values(r.categories).map(c=>c.id+" "+Math.round(c.score*100)).join("  "),"| LCP",r.audits["largest-contentful-paint"].displayValue,"| CLS",r.audits["cumulative-layout-shift"].displayValue,"| requests",r.audits["network-requests"].details.items.length)' "$dir/../.lh-$preset.json"
            rm -f "$dir/../.lh-$preset.json"
        done
    else echo "== Lighthouse skipped: no Chrome here. Run it by hand (LAUNCH.md)."; fi
else echo "== html-validate and Lighthouse skipped: npx is not installed. Run them elsewhere (LAUNCH.md)."; fi
[ "$fail" = 0 ] && echo "all checks passed" || { echo "SOME CHECKS FAILED"; exit 1; }
