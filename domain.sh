#!/usr/bin/env bash
# ./domain.sh <domain>   points example.com and www.example.com at the sites tunnel, through Cloudflare's API.
# Needs: jq, curl, and in the environment
#   CLOUDFLARE_API_TOKEN   an API token with Zone > DNS > Edit (and Zone > Zone > Edit, to add a new zone)
#   SITES_TUNNEL_ID        the id of the "sites" tunnel (server/HOSTING.md)
#   CLOUDFLARE_ACCOUNT_ID  only needed when the domain is not in your Cloudflare account yet
# DRY_RUN=1 prints what it would call and changes nothing. It is safe to run twice.
set -euo pipefail
domain=${1:?usage: ./domain.sh <domain>   (example.com, no www)}
[[ "$domain" =~ ^[a-z0-9-]+(\.[a-z0-9-]+)+$ ]] || { echo "domain looks wrong: $domain" >&2; exit 1; }
if [ -n "${DRY_RUN:-}" ]; then SITES_TUNNEL_ID=${SITES_TUNNEL_ID:-TUNNEL-ID}; fi
: "${SITES_TUNNEL_ID:?set SITES_TUNNEL_ID (server/HOSTING.md)}"
target="$SITES_TUNNEL_ID.cfargotunnel.com"
api=${CF_API:-https://api.cloudflare.com/client/v4}

if [ -n "${DRY_RUN:-}" ]; then
    echo "+ find or add the zone $domain in Cloudflare"
    echo "+ CNAME $domain     -> $target (proxied)"
    echo "+ CNAME www.$domain -> $target (proxied)"
    exit 0
fi
command -v jq >/dev/null || { echo "install jq first" >&2; exit 1; }
: "${CLOUDFLARE_API_TOKEN:?set CLOUDFLARE_API_TOKEN}"

cf() { # cf METHOD PATH [json body]; prints the response, fails on success:false
    local out
    out=$(curl -sS -X "$1" "$api$2" -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" -H 'Content-Type: application/json' ${3:+--data "$3"})
    if [ "$(jq -r .success <<<"$out")" != true ]; then echo "Cloudflare said no ($1 $2): $(jq -c .errors <<<"$out")" >&2; return 1; fi
    echo "$out"
}

zone=$(cf GET "/zones?name=$domain" | jq -r '.result[0].id // empty')
if [ -z "$zone" ]; then
    : "${CLOUDFLARE_ACCOUNT_ID:?$domain is not in this Cloudflare account yet: add it in the dashboard, or set CLOUDFLARE_ACCOUNT_ID and run again}"
    out=$(cf POST /zones "$(jq -nc --arg n "$domain" --arg a "$CLOUDFLARE_ACCOUNT_ID" '{name:$n,account:{id:$a},type:"full"}')")
    zone=$(jq -r .result.id <<<"$out")
    echo "added the zone. Set the domain's nameservers (at its registrar) to: $(jq -r '.result.name_servers | join(", ")' <<<"$out")"
fi

for name in "$domain" "www.$domain"; do
    have=$(cf GET "/zones/$zone/dns_records?name=$name" | jq -r '.result[0].id // empty')
    body=$(jq -nc --arg n "$name" --arg t "$target" '{type:"CNAME",name:$n,content:$t,proxied:true,ttl:1}')
    if [ -n "$have" ]; then cf PUT "/zones/$zone/dns_records/$have" "$body" >/dev/null; echo "updated  $name -> $target"
    else cf POST "/zones/$zone/dns_records" "$body" >/dev/null; echo "created  $name -> $target"; fi
done
echo "zone status: $(cf GET "/zones/$zone" | jq -r .result.status) (active once the nameservers are Cloudflare's)"
