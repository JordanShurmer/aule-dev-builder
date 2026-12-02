# Hosting: where the client sites live

**Free hosting for life** has to be cheap to keep, so it is built the way aule.dev is: files on the one Hetzner VPS
(`ideas-web-1`), Cloudflare in front, a Tunnel so no port is open, deploys over Tailscale SSH.

```
browser ──https──▶ Cloudflare (DNS, CDN, certificate) ──tunnel──▶ cloudflared ──▶ Caddy 127.0.0.1:8088 ──▶ /srv/sites/<domain>/
                                                                  (ideas-web-1)       picks the folder by Host
```

| | aule.dev | the client sites |
|---|---|---|
| Server | Odin binary on `:1892`, systemd `aule-dev-web` | Caddy on `127.0.0.1:8088`, systemd `caddy` |
| Edge | Cloudflare DNS + CDN + Tunnel | the same, through a **second tunnel** (`sites`) |
| Deploy | `rsync` over Tailscale SSH to `/opt/aule-dev-web` | `rsync` over Tailscale SSH to `/srv/sites/<domain>/` |
| New site | a code change and a deploy | a folder. Nothing on the server changes |
| Cost per site | none | none (the domain, about $10 a year, aside) |

Why not make aule-dev-web serve them? It picks a site by Host name in Odin code (`hosted` in `server/main.odin`),
so each client would be a code change and a redeploy of the forge, and a mistake there takes aule.dev down. A static-file server
in front of a folder cannot take anything else down, and the sites keep working whatever happens to the forge.

Why a second tunnel? A tunnel's rules decide which hostnames it carries. aule.dev's tunnel lists its hostnames one by one. The `sites`
tunnel has one catch-all rule, so a client's domain only needs a DNS record pointing at it: no edit to aule.dev's tunnel, ever.

## One-time setup (Jordan, on the server). Nothing here has been run.

1. **Caddy and the folder.**
   ```sh
   scp -r server root@ideas-web-1:/tmp/builder-server
   ssh root@ideas-web-1 'bash /tmp/builder-server/setup.sh'
   ```
   It installs Caddy from Caddy's apt repository if it isn't there, creates `/srv/sites`, installs `server/Caddyfile`,
   and checks Caddy answers on localhost. It does not touch `aule-dev-web`. If something already uses port 8088,
   change it in `Caddyfile` and `cloudflared-sites.yml`.

2. **The tunnel** (a login in the browser is needed once, so this part is by hand). On the server, with `cloudflared` installed (aule.dev already uses it):
   ```sh
   cloudflared tunnel login                      # opens a URL; pick the Cloudflare account that holds the client domains
   cloudflared tunnel create sites               # prints the TUNNEL-ID and writes ~/.cloudflared/<TUNNEL-ID>.json
   id=<TUNNEL-ID>
   useradd --system --no-create-home --shell /usr/sbin/nologin cloudflared 2>/dev/null || true
   install -d -m 750 -o root -g cloudflared /etc/cloudflared
   install -m 640 -o root -g cloudflared ~/.cloudflared/$id.json /etc/cloudflared/$id.json
   sed "s/<TUNNEL-ID>/$id/g" /tmp/builder-server/cloudflared-sites.yml > /etc/cloudflared/sites.yml
   install -m 644 /tmp/builder-server/cloudflared-sites.service /etc/systemd/system/
   systemctl daemon-reload && systemctl enable --now cloudflared-sites
   ```
   (If `cloudflared` is installed somewhere other than `/usr/bin/cloudflared`, fix `ExecStart` in the unit.)
   Check: `systemctl status cloudflared-sites`, and `cloudflared tunnel info sites` shows a connector.

3. **On your machine,** the two things `domain.sh` reads. Keep them out of the repo (a shell profile, or a password manager):
   - `SITES_TUNNEL_ID`: the `TUNNEL-ID` above.
   - `CLOUDFLARE_API_TOKEN`: Cloudflare dashboard → My Profile → API Tokens → Create Token → permissions *Zone · DNS · Edit* and
     *Zone · Zone · Edit*, for all zones in the account. (`CLOUDFLARE_ACCOUNT_ID` too, if you want `domain.sh` to add a zone for a domain that
     isn't in the account yet.) Install `jq` and `rsync` if you lack them.
   - Tailscale SSH to `ideas-web-1`, as `deploy.sh` of aule-dev-web already needs.

4. **Try it once** with a throwaway domain you own, or with `DRY_RUN=1 ./deploy.sh examples/hollow-oak` to see every command first.

## Per client (this is what `./deploy.sh` does)

1. `./build.sh` writes `dist/<domain>/`.
2. `rsync` puts it in `/srv/sites/<domain>/` on the server (root-owned, read-only to everything else, `--delete` so a removed file is removed).
3. `./domain.sh` finds the domain's zone in your Cloudflare account (adds it if it can), and makes `@` and `www` CNAMEs to
   `<TUNNEL-ID>.cfargotunnel.com`, proxied. Cloudflare flattens the apex CNAME and gives the domain its own certificate.
4. Caddy answers `www.` with a redirect to the bare domain, and an unknown host with a 404.

The domain itself: **register it in your Cloudflare account** (dashboard → Domain Registration → Register Domains; sold at cost,
it comes already in a zone, so `domain.sh` has only the records to add). Who is listed as the owner of that registration is a decision for Jordan to make once (README, "Choices to make"); the registration lives in your Cloudflare account either way, and a transfer out to the client's own account is always possible. If the client already owns one, they change its
nameservers to the two Cloudflare gives (`domain.sh` prints them), or you add the two records at their registrar by hand
(`@` and `www` CNAME to the tunnel hostname; only works at a registrar that allows an apex CNAME / ALIAS).

## If the server isn't the right place

`TARGET=pages ./deploy.sh sites/<client>` uploads the same `dist/<domain>/` to Cloudflare Pages with `wrangler` (free, no server of yours).
Then add the domain to the Pages project in the dashboard. It's the escape hatch: use it if the VPS is down, or when a client's
traffic would be too much for one small box. The files are plain, so any static host will do: it is just a folder.

## Keeping the promise

"Free hosting for life" is a promise Jordan keeps. What makes it cheap to keep: no moving parts per site, the folder is the
whole site, and `dist/` can be handed to the client at any time (LAUNCH.md says so). Back up `/srv/sites` with the box's usual
backup, or just keep each client's source folder in a private repo: `./deploy.sh` rebuilds all of it.
