#!/bin/sh
# ./build.sh sites/<client>   ->   dist/<domain>/   (index.html, 404.html, robots.txt, sitemap.xml, images/)
# The client's folder holds site.conf, an images/ folder, and optionally card.png (the 1200x630 link preview).
# No card.png? tools/card.sh makes one, if Chrome is on this machine.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
src=${1:?usage: ./build.sh sites/<client>}
[ -f "$src/site.conf" ] || { echo "build: no $src/site.conf (try ./new-site.sh <client>)" >&2; exit 1; }
out_root=${DIST:-$here/dist}
year=${YEAR:-$(date +%Y)}

domain=$(sed -n 's/^domain[ \t]*=[ \t]*//p' "$src/site.conf" | tr -d '\r' | head -n 1)
case "$domain" in
    ""|*[!a-z0-9.-]*|*..*|.*|*.) echo "build: domain in site.conf must look like example.com (lowercase, no https://, no www)" >&2; exit 1;;
esac
out="$out_root/$domain"
rm -rf "$out"; mkdir -p "$out"

card=
if [ -f "$src/card.png" ]; then cp "$src/card.png" "$out/card.png"; card=1
elif sh "$here/tools/card.sh" "$src" "$out/card.png" 2>/dev/null; then card=1; fi

render() { awk -f "$here/tools/render.awk" -v conf="$src/site.conf" -v tpl="$1" -v themes="$here/template/themes" -v year="$year" ${card:+-v card=1}; }
render "$here/template/index.html" > "$out/index.tmp" || { rm -rf "$out"; exit 1; }
cat -s "$out/index.tmp" > "$out/index.html"; rm "$out/index.tmp"
render "$here/template/404.html" > "$out/404.html"
[ -d "$src/images" ] && cp -R "$src/images" "$out/images"

printf 'User-agent: *\nAllow: /\nSitemap: https://%s/sitemap.xml\n' "$domain" > "$out/robots.txt"
printf '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"><url><loc>https://%s/</loc></url></urlset>\n' "$domain" > "$out/sitemap.xml"

# images the page points at must exist
for f in $(grep -o 'src="[^"]*"' "$out/index.html" | sed 's/^src="//;s/"$//'); do
    [ -f "$out/$f" ] || echo "build: warning: the page uses $f but $src/$f is missing" >&2
done
size=$(wc -c < "$out/index.html" | tr -d ' ')
echo "built $out ($size bytes of HTML)"
