# AGENT.md — aule-dev-builder

## The goal

This is the kit for aule.dev's website package: **a business website for $800, in one day**: a static marketing site that
is the front page for the client's business, with a custom domain and free hosting for life. It is built with the client's
words and photos, and refined with their feedback until it's right. It has no other features: **no forms, no blog, no tracking, no CMS.**
That list is the product. A request for any of it is a separate quote, never a change to the kit.

The kit exists so build day goes to the client's content and feedback and not to setup. Read README.md first; the layout is there.

## Rules

**Simplicity is the feature.** The finished site is one HTML file with its CSS inline, a 404 page, a card picture and the client's images.

- No framework, no build tool, no npm dependencies, no package.json. The generator is POSIX `sh` and `awk` (`tools/render.awk`, `build.sh`) and must
  run under `dash` and `mawk`. Check with `dash ./build.sh examples/second-rise`.
- **No script on the pages**, except the JSON-LD block (data, not code). A link first. If something seems to need JS, it is probably out of scope.
- **No request leaves the page.** Fonts are the system's (the theme's stack), not files; no analytics, widgets, CDNs, embeds or maps. A map is a link.
  `tools/check.sh` enforces this and fails the run.
- **Lighthouse 100, all four, mobile and desktop,** for the example in all four themes. A change that drops one is not finished.
- The HTML validates (`.htmlvalidate.json`). Accessible: real landmarks, a skip link, visible focus, text that passes contrast in light and dark, every image with alt text.
- Mobile first: the narrow layout is the default, the wide one is a `min-width` addition.
- New colours aren't invented per client: a client gets `accent` and one of the four themes. A new look is a new file in `template/themes/`, not a one-off.
- The template stays readable by someone who knows HTML and no awk. Markers are `{{key}}`, `<!--if key-->`, `<!--each list-->`, each alone on a line.

**Client data stays out of this repo.** It's public. `sites/` and `dist/` are ignored; don't force-add them. `examples/` holds invented businesses only (invented
names, `.example` domains, `555-01xx` phone numbers). A new example is welcome if it shows a different look.

**Pushing here deploys nothing.** `deploy.sh`, `domain.sh` and `server/setup.sh` change real things (the server, Cloudflare DNS). Run them only when Jordan asks for a
specific client's launch. Rehearse with `DRY_RUN=1`. `server/setup.sh` is run on the server, by hand, once. It's never run from here.

## Changing things

- **The page:** edit `template/index.html` (and `404.html`), then build the example in all four themes and run `tools/check.sh examples/second-rise`. Look at it on a phone-sized
  window and a desktop one, light and dark.
- **A theme:** one file in `template/themes/`. The part before a `/*--page--*/` line is variables (colours, type, edges; the link-preview card uses them too, and `--hero-bg`, `--hero-ink`, `--hero-mute` if the theme sets them); the part after it, if there is one, goes after the page's own CSS and is for themes that change the layout (`gilded`). No outside files: pictures in a theme are SVG inside the CSS, used as masks. Build the example in the theme, check it light and dark and on a phone, and run `tools/check.sh`.
- **A new field in `site.conf`:** add it to `template/site.conf` with a comment (that file is the reference), use it in the template, and, if it's derived, compute it at the
  top of `BEGIN` in `tools/render.awk`. A missing key must leave its section out, never print an empty box. Keep the minimal config from `README.md` building.
- **The hosting:** `server/Caddyfile` is validated with `caddy validate --adapter caddyfile --config server/Caddyfile`, and it was tested live against a temp folder (unknown host 404,
  `www.` redirect, own 404 page, cache headers). Re-test after any edit. Keep Host handling to the one regexp: it is what keeps a Host header inside `/srv/sites`.
- **The checklists** (INTAKE, BUILD-DAY, LAUNCH) are the kit's other half. When a client's day teaches something, put it there, in the same plain voice.
- **Commits:** small and logical, each one leaving the example building. Authored as Jordan (`Jordan Shurmer <4001261+JordanShurmer@users.noreply.github.com>`).

## Voice

Plain words, short sentences, the voice of aule.dev: it says what it does and doesn't dress it up. The checklists are written for a person with a client on the phone.
