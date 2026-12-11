# render.awk: site.conf + a template -> the finished page. POSIX awk, no dependencies.
#   awk -f tools/render.awk -v conf=site.conf -v tpl=template/index.html -v themes=template/themes -v year=2026 [-v card=1]
# Template syntax:
#   {{key}}  the value, escaped        {{{key}}}  the value as it is (derived HTML only)
#   <!--if key-->...<!--/if-->         kept when the key has a value, or the list has rows
#   <!--each list-->...<!--/each-->    repeated per row; {{1}} {{2}} {{3}} are the row's parts, <!--if 2--> tests one
# Each marker sits alone on its line. Warnings and errors go to stderr; an error exits 1.

function trim(s) { sub(/^[ \t\r]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
function esc(s) { gsub(/&/, "\\&amp;", s); gsub(/</, "\\&lt;", s); gsub(/>/, "\\&gt;", s); gsub(/"/, "\\&quot;", s); return s }
function jsc(s) { gsub(/\\/, "\\\\", s); gsub(/"/, "\\\"", s); gsub(/</, "\\u003c", s); return s }
function warn(m) { print "build: warning: " m > "/dev/stderr" }
function fail(m) { print "build: error: " m > "/dev/stderr"; bad = 1 }
function hexn(c) { return index("0123456789abcdef", tolower(c)) - 1 }
function chan(h,   v) { v = h / 255; return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ^ 2.4 }
function lum(hex) {
    hex = substr(hex, 2)
    if (length(hex) == 3) hex = substr(hex,1,1) substr(hex,1,1) substr(hex,2,1) substr(hex,2,1) substr(hex,3,1) substr(hex,3,1)
    return 0.2126 * chan(hexn(substr(hex,1,1)) * 16 + hexn(substr(hex,2,1))) + 0.7152 * chan(hexn(substr(hex,3,1)) * 16 + hexn(substr(hex,4,1))) + 0.0722 * chan(hexn(substr(hex,5,1)) * 16 + hexn(substr(hex,6,1)))
}
function has(name, row, list) {
    if (name ~ /^[0-9]+$/) return (list SUBSEP row SUBSEP name) in R && R[list, row, name] != ""
    return (V[name] != "") || (N[name] > 0)
}
function opens(l) { return l ~ /^[ \t]*<!--(if|each) [a-z0-9_]+-->[ \t]*$/ }
function closes(l) { return l ~ /^[ \t]*<!--\/(if|each)-->[ \t]*$/ }
function word(l,   t) { t = l; sub(/^[ \t]*<!--(if|each) /, "", t); sub(/-->[ \t]*$/, "", t); return t }
function subst(line, row, list,   out, tok, key, raw, val) {
    out = ""
    while (match(line, /\{\{\{?[a-z0-9_]+\}\}\}?/)) {
        tok = substr(line, RSTART, RLENGTH)
        raw = (substr(tok, 1, 3) == "{{{")
        key = tok; gsub(/[{}]/, "", key)
        if (key ~ /^[0-9]+$/) val = R[list, row, key]
        else if (key in V) val = V[key]
        else { fail("the template wants {{" key "}} and site.conf has nothing for it"); val = "" }
        out = out substr(line, 1, RSTART - 1) (raw ? val : esc(val))
        line = substr(line, RSTART + RLENGTH)
    }
    return out line
}
function render(a, b, row, list,   i, j, d, name, k) {
    for (i = a; i <= b; i++) {
        if (opens(T[i])) {
            d = 0
            for (j = i + 1; j <= b; j++) { if (opens(T[j])) d++; else if (closes(T[j])) { if (d == 0) break; d-- } }
            if (j > b) { fail("an unclosed marker at template line " i); return }
            name = word(T[i])
            if (T[i] ~ /<!--each /) { for (k = 1; k <= N[name]; k++) render(i + 1, j - 1, k, name) }
            else if (has(name, row, list)) render(i + 1, j - 1, row, list)
            i = j
        } else print subst(T[i], row, list)
    }
}

BEGIN {
    if (conf == "" || tpl == "") { fail("usage: render.awk -v conf=... -v tpl=..."); exit 1 }
    section = ""
    while ((getline line < conf) > 0) {
        line = trim(line)
        if (line == "" && section != "about") continue
        if (line ~ /^#/) continue
        if (line ~ /^\[[a-z]+\]$/) { section = substr(line, 2, length(line) - 2); continue }
        if (section == "") {
            eq = index(line, "=")
            if (eq == 0) { warn("site.conf: ignoring \"" line "\" (no =)"); continue }
            V[trim(substr(line, 1, eq - 1))] = trim(substr(line, eq + 1))
        } else if (section == "about") {
            if (line == "") { if (para != "") { P[++np] = para; para = "" } }
            else para = (para == "" ? line : para " " line)
        } else if (line != "") {
            n = ++N[section]
            m = split(line, F, "|")
            for (f = 1; f <= m; f++) R[section, n, f] = trim(F[f])
        }
    }
    if (para != "") P[++np] = para
    close(conf)

    # required
    if (V["name"] == "" || V["name"] == "Your Business Name") fail("site.conf: name is required")
    if (V["tagline"] == "") fail("site.conf: tagline is required")
    if (V["description"] == "") fail("site.conf: description is required")
    if (V["domain"] == "" || V["domain"] !~ /^[a-z0-9-]+(\.[a-z0-9-]+)+$/) fail("site.conf: domain is required, as in example.com (lowercase, no https://, no www)")
    if (V["phone"] == "" && V["email"] == "") fail("site.conf: give a phone or an email so there is a way to reach the business")

    # the template's own sample text must not reach a client's page
    ph_n = split("What you do, for who|One or two plain sentences|Two or three short paragraphs|hello@example.com|(865) 555-0100|100 Main St|A service|What it is and who it's for", PH, "|")
    for (k in V) for (q = 1; q <= ph_n; q++) if (index(V[k], PH[q])) fail("site.conf: " k " still has the template's sample text (\"" PH[q] "\")")
    for (k in R) for (q = 1; q <= ph_n; q++) if (index(R[k], PH[q])) fail("site.conf: a list still has the template's sample text (\"" PH[q] "\")")
    for (q = 1; q <= np; q++) for (z = 1; z <= ph_n; z++) if (index(P[q], PH[z])) fail("site.conf: [about] still has the template's sample text (\"" PH[z] "\")")

    # defaults
    if (V["lang"] == "") V["lang"] = "en"
    if (V["theme"] == "") V["theme"] = "paper"
    if (V["accent"] == "") V["accent"] = "#b45309"
    if (V["about_title"] == "") V["about_title"] = "About"
    if (V["services_title"] == "") V["services_title"] = "What we do"
    if (V["type"] == "") V["type"] = "LocalBusiness"
    if (V["accent"] !~ /^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$/) fail("site.conf: accent must be a hex colour like #b45309")
    if (V["map_url"] != "" && V["map_url"] !~ /^https:\/\//) fail("site.conf: map_url must start with https://")
    if (V["hero_image"] != "" && V["hero_alt"] == "") warn("hero_image has no hero_alt: say what is in the picture")
    if (V["title"] == "") V["title"] = V["name"] " · " V["tagline"]
    if (length(V["description"]) > 160) warn("description is " length(V["description"]) " characters; Google cuts it near 160")
    if (length(V["title"]) > 70) warn("the page title is " length(V["title"]) " characters; set title = in site.conf to something shorter than 60")
    V["year"] = year
    V["url"] = "https://" V["domain"] "/"
    if (card != "") V["og_image"] = V["url"] "card.png"

    # the theme, inlined
    # A theme file is variables; a theme that needs more than variables puts a line holding just /*--page--*/ in it, and what follows
    # that line goes after the page's own rules (the link-preview card only gets the part before it).
    tf = themes "/" V["theme"] ".css"
    if ((getline t < tf) < 0) fail("site.conf: there is no theme called " V["theme"] " (see template/themes/)")
    else {
        into = "theme_css"
        do {
            if (t ~ /^\/\*--page--\*\/[ \t]*$/) { into = "theme_page_css"; continue }
            V[into] = (V[into] == "" ? "" : V[into] "\n") t
        } while ((getline t < tf) > 0)
        close(tf)
    }

    # the text on the accent colour: whichever of white and black reads better
    if (V["accent"] ~ /^#/ && !bad) {
        L = lum(V["accent"])
        white = 1.05 / (L + 0.05); black = (L + 0.05) / 0.05
        V["accent_text"] = (white >= black) ? "#ffffff" : "#000000"
        best = (white >= black) ? white : black
        if (best < 4.5) warn("accent " V["accent"] " is a middling colour for buttons (contrast " sprintf("%.1f", best) ":1, 4.5 is the aim); a darker or lighter accent will pass Lighthouse")
    }

    # the call to action
    ph = V["phone"]; digits = ph; gsub(/[^0-9]/, "", digits)
    if (ph ~ /^\+/) V["phone_href"] = "+" digits
    else if (length(digits) == 10) V["phone_href"] = "+1" digits
    else V["phone_href"] = digits
    if (V["phone"] != "") { V["cta_href"] = "tel:" V["phone_href"]; if (V["cta_text"] == "") V["cta_text"] = "Call " V["phone"] }
    else { V["cta_href"] = "mailto:" V["email"]; if (V["cta_text"] == "") V["cta_text"] = "Email us" }

    # the about text, one <p> per paragraph
    for (p = 1; p <= np; p++) V["about_html"] = V["about_html"] (p > 1 ? "\n" : "") "        <p>" esc(P[p]) "</p>"
    if (np > 0) V["about"] = "yes"

    # the favicon: the first letter on the brand colour, as a data: URI (no request)
    ini = toupper(substr(V["name"], 1, 1)); if (ini !~ /^[A-Z0-9]$/) ini = ""
    svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16'><rect width='16' height='16' rx='3' fill='" V["accent"] "'/><text x='8' y='12.5' font-size='11' font-family='sans-serif' font-weight='700' text-anchor='middle' fill='" V["accent_text"] "'>" ini "</text></svg>"
    gsub(/</, "%3C", svg); gsub(/>/, "%3E", svg); gsub(/#/, "%23", svg)
    V["favicon"] = "data:image/svg+xml," svg

    # the structured data search engines read
    j = "{\"@context\":\"https://schema.org\",\"@type\":\"" jsc(V["type"]) "\",\"name\":\"" jsc(V["name"]) "\",\"description\":\"" jsc(V["description"]) "\",\"url\":\"" jsc(V["url"]) "\""
    if (V["phone"] != "") j = j ",\"telephone\":\"" jsc(V["phone_href"]) "\""
    if (V["email"] != "") j = j ",\"email\":\"" jsc(V["email"]) "\""
    if (V["address"] != "") j = j ",\"address\":\"" jsc(V["address"]) "\""
    if (card != "") j = j ",\"image\":\"" jsc(V["og_image"]) "\""
    V["jsonld"] = j "}"

    # the template
    nt = 0
    while ((getline line < tpl) > 0) T[++nt] = line
    close(tpl)
    if (nt == 0) fail("could not read the template " tpl)
    if (bad) exit 1
    render(1, nt, 0, "")
    if (bad) exit 1
    exit 0
}
