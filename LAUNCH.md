# Launch checklist

Run it top to bottom before the client signs off, and again the moment DNS goes live. `tools/check.sh sites/<client>` does the
automatic half (no outside requests, valid HTML, Lighthouse); the rest is eyes and a phone. Tick each box.

Site folder: `sites/<client>/` · Domain: `____` · Date: `____`

## 1. The content is right

- [ ] Every name, phone number, email, address and hour matches what the client sent (read them against the intake, character by character; this is where mistakes cost the client money)
- [ ] The phone link dials the right number. **Tap it on your phone.** The email link opens a message to the right address.
- [ ] Prices, if shown, are the client's current ones
- [ ] The words are read aloud once, start to end, for typos. Names are spelled as the client spells them
- [ ] The photos are the client's to use, are sharp, and each has plain alt text
- [ ] Anything legal they need (licence number, allergens, "licensed and insured") is in the footer
- [ ] The "Website by aule.dev" credit is there only if the client okayed it

## 2. The page is fast, accessible and private

Run `tools/check.sh sites/<client>`, or by hand: Chrome DevTools → Lighthouse (mobile), on the live domain once it works.

- [ ] Lighthouse: Performance, Accessibility, Best Practices, SEO are all 100 (or you know exactly why not, and it's written down)
- [ ] The HTML validates (`npx html-validate dist/<domain>/index.html`)
- [ ] **Nothing leaves the page:** DevTools → Network on a hard reload shows only the domain's own files. No fonts, scripts, analytics, maps or widgets from anywhere else
- [ ] No cookies: DevTools → Application → Cookies is empty
- [ ] Keyboard: Tab goes through every link in a sensible order, each shows a focus ring, and the "Skip to content" link appears first
- [ ] Zoom the page to 200%: nothing is cut off or overlapping
- [ ] Dark mode (your system setting, or DevTools → Rendering → prefers-color-scheme): still readable
- [ ] Print preview isn't a mess (people print hours and directions)

## 3. Search and sharing

- [ ] `<title>` is the business and what it does (60 characters or fewer reads best); the description is a plain sentence with the town in it
- [ ] The canonical link and `og:url` are the real `https://<domain>/`
- [ ] The link preview works: paste the URL into a text message or a Slack message to yourself, or use the sharing debugger of Facebook / LinkedIn. It shows the card (`card.png`, the 1200x630 picture)
- [ ] The favicon shows in the browser tab (the first letter on the brand colour, unless you gave the client's own)
- [ ] `/robots.txt` and `/sitemap.xml` load, and `/nothing-here` gives the site's own 404 page, not a server one
- [ ] The structured data (`LocalBusiness` in the page) has the right name, phone and address: paste the URL into https://search.google.com/test/rich-results

## 4. The domain and HTTPS

- [ ] The domain is registered and its renewal is arranged (it's in the Cloudflare account, with auto-renew on)
- [ ] `./domain.sh <domain>` ran with no error, and Cloudflare shows the zone as **Active**. If the domain is the client's own, its nameservers at the registrar are the two Cloudflare gave
- [ ] DNS: `dig +short <domain>` and `dig +short www.<domain>` answer with Cloudflare addresses (proxied)
- [ ] `https://<domain>/` loads with the lock and **no certificate warning**. (Cloudflare issues the certificate itself within minutes of the zone going active)
- [ ] `https://www.<domain>/` goes to the bare domain; `http://<domain>/` goes to `https://`. (In Cloudflare: SSL/TLS → Edge Certificates → **Always Use HTTPS** on.) Test all three
- [ ] No redirect loop or "too many redirects". (The SSL/TLS mode doesn't matter to a tunnel, since Caddy answers plain http on localhost; if you ever do see a loop, look at Cloudflare's SSL/TLS settings and any page rules first)
- [ ] Any email the client already uses on this domain still works: send a test message to it (only matters when the nameservers moved)
- [ ] Mobile: open the live URL on a real phone **on mobile data, not your Wi-Fi**: it loads, it reads well, the call button dials, the map link opens

## 5. Sign-off

- [ ] The client has seen the **live** version, on their own phone
- [ ] They have replied in writing: "approved" (an email or text is fine; keep it)
- [ ] Any out-of-scope asks have been quoted separately or politely declined, and the client knows which

## 6. Hand over: who owns what

- [ ] **The content and the site files are theirs.** Send them `dist/<domain>/` as a zip: it is the entire website, and works on any host. They can walk away with it at any time.
- [ ] **The source** (`sites/<client>/`: `site.conf` and `images/`) goes in a private repo or folder you keep; offer a copy.
- [ ] **The domain:** tell them where it's registered, who the listed owner is, and how a transfer to them works if they ever ask
- [ ] **The hosting is yours, free, for as long as you run it,** and they know it's static: it needs no updates, plugins or logins to stay up
- [ ] **How to ask for a change:** email `request@aule.dev`. Small tweaks in the first week are included; after that, one quick change is fine, and a pattern of them is a quote
- [ ] **What it doesn't do,** one last time: no forms, no blog, no tracking, no editing screen. It is the page, and it stays the page
- [ ] The **handover email** goes out (below), and the folder is committed

> Subject: Your website is live: <domain>
>
> Hi <name>,
>
> Your site is live at https://<domain>/. Thanks for the quick feedback today.
>
> The short version of what you have:
> - The website and everything on it are yours. The attached zip is the whole site, and it works on any host if you ever want to move.
> - I host it free, for life, and it needs nothing from you: no logins, updates or plugins.
> - Your domain <domain> is registered with <where>, and renews each year. <who is listed as the owner>
> - Small tweaks to the words, hours or photos over the next week are on me. Send them to request@aule.dev. After that, one quick change here and there is fine; just ask.
> - It's a single page with no forms, blog or tracking, on purpose.
>
> If you ever want something more, a form, a booking page, more pages, I'll quote it separately. No pressure.
>
> <you>

## 7. After

- [ ] Put the client's folder in its private repo: `git add -A && git commit -m "<client>: launched"`
- [ ] Note the launch in your own list: client, domain, date, renewal date
- [ ] A week later: ask if they'd like any tweaks and, once they're happy, if they'd say a line you can quote
