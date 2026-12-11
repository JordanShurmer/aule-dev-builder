# Dry run: Second Rise Bakery

A made-up Knoxville bakery, built end to end with the kit to find what was wrong with it. Nothing here is a real business; the domain is
reserved for examples and the pictures are drawn in SVG.

**How it was made:** `site.conf` filled in from an invented intake (INTAKE.md's list), four SVG pictures for `images/`, `./build.sh examples/second-rise`,
`tools/check.sh examples/second-rise`. Nothing was deployed: `DRY_RUN=1 ./deploy.sh examples/second-rise` prints the ssh, rsync and DNS steps and stops.

**Result** (`paper`, mobile and desktop presets, served by a local static server, so it measures the page, not the host):

| | Performance | Accessibility | Best practices | SEO | LCP | CLS | requests |
|---|---|---|---|---|---|---|---|
| mobile | 100 | 100 | 100 | 100 | 0.8 s | 0 | 5 |
| desktop | 100 | 100 | 100 | 100 | 0.2 s | 0 | 5 |

The same content in `clean` and `bold` also scored 100 / 100 / 100 / 100. The HTML validates (html-validate). The page is 12 KB. It makes no outside request.
The five requests are the page and its four pictures (the card is only for link previews).

**Later, in `gilded`** (the example now uses it, with pictures redrawn to match): the same four 100s on mobile and desktop (LCP 1.0 s and 0.2 s, CLS 0), accessibility 100 in dark too, 44 KB
for the page and its four pictures, no outside request. The page is bigger than `paper`'s 12 KB because the theme carries its own layout and two drawn ferns (as SVG masks in the CSS).
The example has no street address and no social links, on purpose: the street it first had was a real one.

**What the dry run found, and was fixed:**

- The template had no explicit `<head>`/`<body>`. Legal HTML, but validators complained: added.
- A bad `domain` in `site.conf` made `build.sh` create a stray folder before failing: it now checks the domain first.
- Optional sections left runs of blank lines in the output: squeezed.
- A fresh `site.conf` with only the name and domain changed built a page full of the template's sample text: the build now refuses until every sample line is replaced.
- The first Caddy config answered an empty 200 for everything (the site address `127.0.0.1:8088` made Caddy match on that host name, not the visitor's): now `:8088` bound to localhost.
  The 404 page and the picture cache headers were also wrong at first. All of it was found by running Caddy against a temp folder, and is tested in AGENT.md's list.
- A minimal `site.conf` (name, tagline, description, domain, email) builds a valid page; a broken one fails with a plain message for each problem.

**Not tested:** anything that needs the real server or Cloudflare: `server/setup.sh`, the tunnel, `rsync` (not installed on the build machine), `domain.sh` against the real API (it was run against a stand-in for
the API that returned the response shapes from Cloudflare's docs), and `TARGET=pages`.
