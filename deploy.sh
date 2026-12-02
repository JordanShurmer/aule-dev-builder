#!/usr/bin/env bash
# ./deploy.sh sites/<client>   builds the site, puts it on the server, and points the domain at it.
#
#   TARGET=vps    (default) rsync to /srv/sites/<domain>/ on ideas-web-1 over Tailscale SSH, then ./domain.sh.
#                 Needs the one-time server setup in server/HOSTING.md.
#   TARGET=pages  Cloudflare Pages through wrangler: nothing to set up on the server; the domain is then added in
#                 the Pages dashboard. Use it if the server is down or you'd rather not host the site yourself.
#
#   SERVER=root@ideas-web-1   where to rsync (same default as aule-dev-web's deploy.sh)
#   NO_DOMAIN=1               skip the DNS step (the site is uploaded, the domain is left alone)
#   DRY_RUN=1                 build for real, but only print the ssh / rsync / DNS / wrangler commands
set -euo pipefail
cd "$(dirname "$0")"
src=${1:?usage: ./deploy.sh sites/<client>}
TARGET=${TARGET:-vps}
SERVER=${SERVER:-root@ideas-web-1}
REMOTE_ROOT=${REMOTE_ROOT:-/srv/sites}

run() { if [ -n "${DRY_RUN:-}" ]; then printf '+ %s\n' "$*"; else "$@"; fi; }

./build.sh "$src"
domain=$(sed -n 's/^domain[ \t]*=[ \t]*//p' "$src/site.conf" | tr -d '\r' | head -n 1)
out="dist/$domain"

case "$TARGET" in
vps)
    run ssh "$SERVER" "mkdir -p $REMOTE_ROOT/$domain"
    # Root-owned and not group/other writable, like aule-dev-web's deploy: Caddy can read it and nothing can change it.
    run rsync -az --delete --chown=root:root --chmod=Dgo-w,Fgo-w "$out/" "$SERVER:$REMOTE_ROOT/$domain/"
    if [ -z "${NO_DOMAIN:-}" ]; then
        if [ -n "${DRY_RUN:-}" ] || [ -n "${CLOUDFLARE_API_TOKEN:-}" ]; then ./domain.sh "$domain"
        else echo "no CLOUDFLARE_API_TOKEN: skipped the DNS step. Run ./domain.sh $domain when it's set (or point the domain by hand: LAUNCH.md)."; fi
    fi
    ;;
pages)
    project=$(echo "$domain" | tr . -)
    run npx --yes wrangler pages deploy "$out" --project-name "$project" --branch main
    echo "now add $domain as a custom domain of the Pages project $project (Cloudflare dashboard > Workers & Pages)"
    ;;
*) echo "TARGET is vps or pages" >&2; exit 1 ;;
esac

if [ -z "${DRY_RUN:-}" ]; then
    echo "checking https://$domain/ ..."
    for _ in 1 2 3 4 5 6; do
        if curl -fsS -o /dev/null --max-time 10 "https://$domain/"; then echo "✓ $domain is live"; exit 0; fi
        sleep 10
    done
    echo "not answering yet: DNS and the first Cloudflare certificate can take a few minutes. LAUNCH.md has what to check."
fi
