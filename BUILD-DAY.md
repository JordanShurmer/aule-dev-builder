# Build day: the runbook

One day, start to live. Times are for a 9 to 5 day; slide them to fit. The point of the schedule is the **order**: content in first,
a real site on screen early, the client looking at it by midday, and the domain started before lunch because DNS is the part that waits.

**The day before:** the intake is back (INTAKE.md), the domain is bought or its login access is arranged, `./new-site.sh <client>` has made
`sites/<client>/`. A day with no intake isn't a build day. Move it.

## The day

| When | What | Done when |
|---|---|---|
| 8:30 | **Read the intake once, whole.** Make a list of what's missing and ask for it now by text or email. | You know every gap. |
| 9:00 | **Fill `site.conf`.** Copy the words in as the client gave them, tidy for typos, shorten the tagline to one breath. | `./build.sh sites/<client>` runs with no errors. |
| 9:30 | **Pictures.** Resize (below), name them plainly (`shop-front.webp`), write the alt text, set `hero_image` and `[photos]`. | The pictures are in `images/`, each under 200 KB. |
| 10:00 | **Pick the look.** Set `theme` and `accent`; look at it on your phone (`python3 -m http.server -d dist/<domain> 8000`). Try the other two themes; pick the best, not the first. | You'd be happy to show it to a stranger. |
| 10:30 | **Start the domain.** Register it (or have the client change their nameservers), then `./domain.sh <domain>`. DNS can take from minutes to hours: start it now so it's ready at the end. | Cloudflare shows the zone; nameservers set. |
| 11:00 | **Check it:** `tools/check.sh sites/<client>`. Fix what it says. Read the page aloud once, looking for the typo you'll miss otherwise. | All checks pass, Lighthouse is 100s. |
| 11:30 | **Deploy to the real address** (`./deploy.sh sites/<client>`) so the first version the client sees is the real URL, not a screenshot. Until DNS is live, send them a screenshot of phone and desktop instead. | The page loads at the domain, or you have the screenshots. |
| 12:00 | **Send round 1 to the client.** The link or screenshots and one question: "What's wrong, what's missing, what would you change?" | Sent. Then lunch. |
| 12:00 to 1:00 | Lunch. They read it. | |
| 1:00 | **Feedback round 1.** Collect everything on one list (text, call, forwarded email). Do all of it in one pass, not drip by drip. Anything out of scope goes on a second list. | The list is done and the changes are made. |
| 2:00 | **Send round 2** ("Here's the version with your changes.") and tell them what you did *not* do and why. | Sent. |
| 2:00 to 3:00 | Time to breathe: re-run `tools/check.sh`, test the phone link and the email link from your own phone, verify the hours and the address against the intake. | |
| 3:00 | **Feedback round 2**, the same way: one list, one pass. Most sites are done here. | |
| 4:00 | **Round 3, the last big one,** if they need it: send the version, take the final list. | |
| 4:30 | **Sign-off.** Ask for the plain yes in writing: "Reply 'approved' and I'll leave it as it is." Run LAUNCH.md top to bottom. | You have the "approved" message. |
| 5:00 | **Hand over.** The handover email (LAUNCH.md). Commit the client's folder to its own private repo. | Done. |

If a round goes long, the order stays: **live first, then perfect.** A site that's live at 5 and gets two small tweaks on
Thursday beats one that's perfect and live in a week. (Small tweaks in the days after launch are part of the job. See below.)

## Resizing pictures (no tools to install beyond ImageMagick or `cwebp`)

```sh
magick input.jpg -auto-orient -resize 1200x800^ -gravity center -extent 1200x800 -quality 80 images/name.webp
# or: cwebp -q 80 -resize 1200 800 input.jpg -o images/name.webp
```
3:2 landscape, 1200 px wide, 200 KB or less. Rename them plainly. The page crops to 3:2 either way.

## Feedback: what is "refinement" and what is a new job

The promise is that the site is built around what they want and refined with their feedback until it's right. That covers
**anything about this one page**: the words, the order of things, the photos, the colour, the look (any of the three), the
details (hours, prices, links, spelling). Do it gladly and as many times as it takes within the build day, plus small tweaks
for a week after launch.

**Out of scope: a separate quote.** Say "that's a great idea, and it's a separate piece of work; I'll send you a quote" in the same
breath as no. No guilt either way.

- A **form** of any kind (contact, quote request, newsletter signup), or **online booking, ordering, or payments**
- A **blog**, news, or anything they'd have to keep updating; a **CMS** or a way for them to edit the site themselves
- **Analytics, tracking, pixels, chat widgets, cookie banners,** or other third-party scripts
- **More pages** (about, menu, gallery, contact on their own pages): this is a front page. Everything fits on it.
- **A logo, branding, or photography.** Work with what they have
- **Writing from scratch** beyond tidying their words. Light editing is in; a rewrite of everything is a separate job
- **Business email** at the domain (`you@theirname.com`) or moving email from another provider
- **Another language**, a second site, or a redesign with a new theme in a different shape
- **Ongoing changes after the first week** ("we changed our hours again"). One quick update is fine; a pattern of them is a retainer or a quote
- **A domain they already own with a messy history** (email on it, an old site that has to be kept, a registrar that locks it): the nameserver move can need its own hour

## When it goes wrong

- **DNS isn't live by 5.** Not your failure and not theirs: say so, show the screenshots, and keep checking. Run LAUNCH.md the moment it's live. Confirm the registrar nameservers are Cloudflare's.
- **They can't decide.** Offer two versions only (two themes, or two taglines). Never three.
- **They send photos at 4:45.** Add them tomorrow. Say it's a tweak, not a delay.
- **They ask for something out of scope again after you've said no.** Send the quote, once, and move on.
