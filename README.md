# aule-dev-builder

The kit behind **[aule.dev/website](https://aule.dev/website)**: a business website for $800, live in one day, with a custom domain and
free hosting for life. A static marketing site that is the front page for a business, and nothing else: no forms, blog, tracking or CMS.

This repo is everything that makes the day go smoothly:

- a **template**: one HTML file with its CSS inline, four looks to choose from, fast and accessible out of the box
- a **content file**, `site.conf`, that the client's answers go into, and a tiny **generator** that turns it into the site
- three checklists: **INTAKE.md** (what to get from the client), **BUILD-DAY.md** (the day, hour by hour), **LAUNCH.md** (what to check before and after going live)
- **deploy.sh** and **domain.sh**: put the site on the server and point the domain at it
- a finished **example**, built with the kit as a dry run: `examples/second-rise/`, a made-up Knoxville bakery

There is no framework, no npm, no build tool and no script on the pages: `sh`, `awk`, and HTML and CSS as the browser ships them.
Nothing on a page is fetched from anywhere else (no font files, no analytics, no maps): the whole site is one HTML file, a 404 page, and
the client's pictures.

## The one-minute tour

```sh
./new-site.sh my-client                 # makes sites/my-client/site.conf, with every key explained
$EDITOR sites/my-client/site.conf       # fill it in from the intake; drop photos in sites/my-client/images/
./build.sh sites/my-client              # -> dist/<domain>/ : index.html, 404.html, card.png, robots.txt, sitemap.xml, images/
tools/check.sh sites/my-client          # no outside requests, valid HTML, Lighthouse 100s
DRY_RUN=1 ./deploy.sh sites/my-client   # prints what a deploy would do; then drop DRY_RUN to do it
```

Try it now, with nothing to set up: `./build.sh examples/second-rise && python3 -m http.server -d dist/secondrisebakery.example 8000`
and open <http://localhost:8000>. The example is in `gilded`. Change `theme = gilded` to `paper`, `clean` or `bold` in `examples/second-rise/site.conf` (and `accent` with it: `gilded` wants a brass like `#c9a44c`, `paper` a brick like `#9a3412`) and rebuild to see the other looks.

## How a client's site gets made

1. **Intake** (the day before). Send the list in [INTAKE.md](INTAKE.md). Get the words, the photos, the hours, the domain.
2. **Fill `site.conf`.** One plain file: `key = value` lines, and a few lists (`[services]`, `[hours]`, `[photos]`, `[links]`, `[about]`). Leave a key out and that part of the page is left out.
   The build refuses to run while any of the template's sample text (the "Two or three short paragraphs" lines, `hello@example.com`...) is still in the file.
3. **Build and look.** `./build.sh` makes the site into `dist/<domain>/`. Open it on your phone. Try the four looks.
4. **Check.** `tools/check.sh` fails if anything leaves the page, if the HTML is invalid, or if Lighthouse drops from 100.
5. **Deploy.** `./deploy.sh sites/<client>` puts the files on the server and points the domain at them. See "Where it's hosted".
6. **Feedback rounds** with the client, as in [BUILD-DAY.md](BUILD-DAY.md): collect all the changes in one list, change, rebuild, redeploy. Each redeploy is the same one command.
7. **Launch checklist** ([LAUNCH.md](LAUNCH.md)), the client's "approved", and the handover.

## The four looks

Set `theme =` in `site.conf`. Each is one small CSS file in `template/themes/` that sets colours, type and edges (they all follow the visitor's light or dark setting).

| theme | feels like | good for |
|---|---|---|
| `paper` | warm cream, a serif, soft corners | bakeries, cafes, shops, makers |
| `clean` | white, a plain sans, round corners | clinics, offices, consultants |
| `bold` | heavy uppercase type, hard edges, thick borders | trades, gyms, bars |
| `gilded` | bottle green and ivory, a brass accent, a Didone serif, thick rules, ferns | florists, hotels, restaurants, jewellers, anyone selling the good version of something |

`accent =` is the brand colour (buttons and rules). The text on buttons is chosen black or white for you, and the build warns if the colour
can't be read comfortably. To add a look, copy a theme file, change its variables, and it's available by its file name.
A theme that needs more than variables (`gilded` has its own layout, rules and drawn ferns) adds a line holding just `/*--page--*/` to its file: what comes after it is put after the page's own CSS, and the link-preview card only gets what comes before it. The botanicals are small SVGs inside the CSS, used as masks, so nothing is fetched.
The page itself (`template/index.html`) is plain HTML with a few marker comments (`<!--if services-->`, `<!--each hours-->`, `{{name}}`):
read the file, it's short. The rules are at the top of `tools/render.awk`.

## Where it's hosted

The same way aule.dev is: one small Hetzner VPS, Cloudflare in front (DNS, CDN, the certificate, and a Tunnel so no port is open),
deploys over Tailscale SSH. A client's site is a folder, `/srv/sites/<domain>/`, that Caddy serves by hostname; a second Cloudflare Tunnel with one
catch-all rule brings every client domain to Caddy. So **adding a client changes nothing on the server except a new folder and two DNS records**, and
none of it touches aule-dev-web. All of it, and why, is in [server/HOSTING.md](server/HOSTING.md).

**What's left to do once, on Jordan's side** (nothing here has been run on the real server):

1. Run `server/setup.sh` on `ideas-web-1` (installs Caddy, makes `/srv/sites`, installs the config).
2. Create the `sites` tunnel and start `cloudflared-sites` (the commands are in server/HOSTING.md; one browser login).
3. Put `CLOUDFLARE_API_TOKEN` and `SITES_TUNNEL_ID` in your shell for `domain.sh`.

After that, `./deploy.sh sites/<client>` is the whole deploy and the domain hookup. If you'd rather not use the server for a client, `TARGET=pages ./deploy.sh ...`
uploads the same files to Cloudflare Pages.

## Layout

```
README.md  AGENT.md            this, and the rules for whoever (or whatever) edits the repo
INTAKE.md  BUILD-DAY.md  LAUNCH.md
new-site.sh                    sites/<client>/site.conf from the template
build.sh                       site.conf + template -> dist/<domain>/
deploy.sh  domain.sh           upload, and point the domain (DRY_RUN=1 to rehearse)
template/
  index.html  404.html         the page and its not-found page; plain HTML with markers
  card.html                    the 1200x630 link-preview picture, rendered with headless Chrome if present
  site.conf                    the reference: every key, with comments. new-site.sh copies it
  themes/{paper,clean,bold,gilded}.css
tools/
  render.awk                   the whole generator (POSIX awk)
  card.sh                      makes card.png from the tagline and theme
  check.sh                     outside requests, html-validate, Lighthouse
server/
  HOSTING.md                   how it's hosted, and the one-time setup
  Caddyfile  setup.sh          the site server, and the script that installs it (run on the server, by hand)
  cloudflared-sites.{yml,service}
examples/second-rise/          the dry run: a made-up Knoxville bakery
sites/                         your clients' folders. Git ignores it: client details stay out of this public repo
dist/                          build output. Git ignores it
```

## Client details stay out of this repo

The repo is public. `sites/` and `dist/` are in `.gitignore`. A client's folder (their phone number, their photos) belongs in a
private repo of its own, or just in a folder you back up. The `examples/` folder is invented: nobody real lives there.

## Choices to make once

These are the things the kit assumes, because something had to be assumed. Change any of them in one place:

- **Who is the registered owner of the domain**, Jordan or the client? (Hosting and DNS stay in Jordan's Cloudflare either way.)
  The domain costs about $10 a year, forever, per client: that's the real cost of "free for life".
- **Hosting on the one VPS** vs. Cloudflare Pages (`TARGET=pages`). The VPS is cheap and consistent but a single point of failure.
- **The "Website by aule.dev" footer link** is on by default (`credit = yes`) and the client is asked. Blank it to remove it.
- **Payment and agreement** aren't in the kit. BUILD-DAY.md doesn't say when the $800 is collected.
- **A licence.** The repo has none yet, which means "all rights reserved". Add one if you want others to use the kit.
