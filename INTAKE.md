# Intake: what to collect from the client

Send this list (or the short email at the bottom) **the day before** the build day, and get the answers back by the evening.
Build day goes to the site and the feedback, not to chasing a phone number. Fill the answers into `sites/<client>/site.conf`
(`./new-site.sh <client>` makes it); the key in `site.conf` is in brackets.

What a site holds is fixed: one page, no forms, blog, tracking or CMS. If the client asks for any of that, it's a separate
quote (see BUILD-DAY.md, "Out of scope"). Say so now, kindly, so it's no surprise at 3pm.

## Must have (no build day without these)

- [ ] **Business name**, spelled and capitalized the way they want it. `[name]`
- [ ] **What they do and for whom, in one line.** It becomes the big headline. `[tagline]`
  Example: "Bread baked every morning in Old City." Not: "Welcome to our website."
- [ ] **A way to reach them**: a phone number customers can call, and/or an email that someone reads every day. `[phone]` `[email]`
- [ ] **Their town** (and the address, if customers visit). `[address]`
- [ ] **Hours**, if customers visit or call. Holidays and "by appointment" included. `[hours]`
- [ ] **What they offer**, 3 to 8 lines: the name, a price or "from $X" (optional), and a sentence. `[services]`
- [ ] **A short "about"**: how long they've been at it, who they are, why pick them. Two or three short paragraphs. Bullet notes are fine; you can tidy the words. `[about]`
- [ ] **Their email, or a phone, for you**, to reach them during the day (for feedback rounds).
- [ ] **The domain they want**, with two or three alternatives. See "The domain" below.
- [ ] **Who decides.** One person who says "yes, that's right" at sign-off.

## Make it theirs

- [ ] **Logo**, if they have one (SVG or a big PNG). No logo? The name set in type is a fine logo. Say so; don't design one.
- [ ] **Photos**: 3 to 6 of the place, the work, the people, the product. Phone photos are fine: landscape, sharp, in daylight.
  One goes at the top (`[hero_image]`); the rest go in the gallery (`[photos]`). No photos? The page works without them.
  (Only photos they took or have paid for. No pictures pulled from Google.)
- [ ] **A short description for each photo**, for people who can't see it. `[alt text]`
- [ ] **Brand colour**, one: a hex code (`#9a3412`), or "the red on our sign" and you pick. `[accent]`
- [ ] **A look**: show them the four (`paper` warm and old-fashioned, `clean` white and calm, `bold` loud and square, `gilded` green, ivory and brass) from `template/themes/` or `examples/`. `[theme]`
- [ ] **A site they like**, one or two, and what they like about it. (A feel to aim at. We build the same one-page site either way.)
- [ ] **Social links** they want in the footer: Instagram, Facebook, etc. `[links]`
- [ ] **A map link**: a Google Maps or OpenStreetMap link to the address. You make it. `[map_url]`
- [ ] **The credit line**: "Website by aule.dev" in the footer is on by default; ask if it's okay. `[credit]`

## The domain (the part that takes the longest, so start it early)

- [ ] **Do they already own a domain?** If yes:
  - [ ] Where is it registered (GoDaddy, Namecheap, Squarespace...)?
  - [ ] Who can log in there, and will they be on the phone or screen-share while you change the nameservers? (Or they can do it from your two-line instructions: the two Cloudflare nameservers.)
  - [ ] Is anything else using it (an email service, an old site)? Moving the nameservers would break email unless the email records are copied over first. **Ask this every time.**
- [ ] If not: **pick the name together.** Short, easy to say on the phone, `.com` first, then `.net`/`.co` and the local ones (`.biz`, `.us`).
  Check it's free before promising it. You register it in your Cloudflare account (at cost; the package includes it). Decide with the client **who is listed as the owner** of the registration and say it plainly: the README lists this as a choice to make once, so the answer is always the same one.
- [ ] A business **email at the domain** (`hello@theirname.com`) is not part of the package. If they ask, it's a separate quote, or they keep the email they have.

## Things to know before you start (you, not them)

- [ ] Do they sell anything online, take bookings, or want a contact form? **Not in this package.** A phone number, an email link and a map link do the job; say that out loud now. Offer a separate quote if they need more.
- [ ] Is there a deadline (a grand opening, a sign being printed with the address on it)? Then pick the day around it.
- [ ] Is there anything legal that must appear (licence number, "licensed and insured", allergens, a disclaimer)? Put it in the footer.
- [ ] Any words you must not say, or things they'd hate to see?

## The short email to send the day before

> Subject: Your website tomorrow: what I need from you
>
> Hi <name>,
>
> Tomorrow I'll build your website. To have it live by the end of the day, please send me the following by tonight:
>
> 1. Your business name, and one line about what you do and for whom
> 2. Phone and/or email for customers
> 3. Address and hours
> 4. What you offer, with prices if you want them shown
> 5. A few sentences about you and the business
> 6. 3 to 6 photos (phone photos are fine) and your logo if you have one
> 7. The domain you'd like (or two or three ideas), and who to ask if you already own one
>
> It's one page, with no forms or blog. I'll send you the first version around midday, and we'll go from there until it's right.
>
> <you>
