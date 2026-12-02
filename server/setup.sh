#!/usr/bin/env bash
# One-time setup of the client-sites host: Caddy on localhost:8088, serving /srv/sites/<domain>/ by Host.
# Run it ON the server (ideas-web-1), as root, from a copy of this server/ folder:
#     scp -r server root@ideas-web-1:/tmp/builder-server && ssh root@ideas-web-1 'bash /tmp/builder-server/setup.sh'
# Nothing in the builder repo runs this for you. It leaves aule-dev-web's service alone (that one is on :1892).
# After it: server/HOSTING.md, "the tunnel", for the Cloudflare half.
set -euo pipefail
cd "$(dirname "$0")"
[ "$(id -u)" = 0 ] || { echo "run as root" >&2; exit 1; }

if ! command -v caddy >/dev/null 2>&1; then
    # Caddy's own apt repository (https://caddyserver.com/docs/install#debian-ubuntu-raspbian)
    apt-get update
    apt-get install -y debian-keyring debian-archive-keyring apt-transport-https curl gpg
    curl -fsSL https://dl.cloudsmith.io/public/caddy/stable/gpg.key | gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
    curl -fsSL https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt > /etc/apt/sources.list.d/caddy-stable.list
    apt-get update
    apt-get install -y caddy
fi

# The one folder the sites live in: root-owned, readable by Caddy, writable by nobody else.
install -d -m 755 -o root -g root /srv/sites

# The config. Check it before it replaces the working one.
caddy validate --config ./Caddyfile --adapter caddyfile
install -D -m 644 ./Caddyfile /etc/caddy/Caddyfile
systemctl enable caddy
systemctl reload-or-restart caddy

# It answers on localhost only.
sleep 1
code=$(curl -s -o /dev/null -w '%{http_code}' -H 'Host: nothing.invalid' http://127.0.0.1:8088/ || true)
echo "caddy on 127.0.0.1:8088 answers an unknown host with $code (404 is right)"
echo "next: the Cloudflare tunnel for the sites (server/HOSTING.md)"
