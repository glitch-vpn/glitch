# B-0572: The design pages and their digest are too large to find one's way in, for a person or an agent

Domain: design, repo
Kind: debt
Weight: gets in the way
Found: 2026-11-24, the person, after asking why a design round costs 250–400k tokens
Related: B-0582

## What happens

Measured on oss 231dbdcc:

| What | Size | About tokens |
|---|---|---|
| `.claude/skills/glitch-design-system/SKILL.md`, the digest every designer loads first | 427 KB | 110k |
| `docs/map/design-index.md`, the generated index | 240 KB | 60k |
| `design/cross-platform/kit-tv.jsx`, every TV card in one file | 193 KB | 50k |
| `design/cross-platform/kit-servers.jsx` | 120 KB | 30k |
| all of `design/cross-platform/`, 46 files in one folder | 1.5 MB | |

A designer reads the digest whole, then one or two huge kit files where components, specimens and
long Russian rule texts (as JSX string literals) sit together. Every agent turn re-reads the whole
context, so a round that draws two frames costs 250–400k. A person opening `design/` gets lost: too
much in one place, and no navigation (the person, 2026-11-24).

The pages are no longer kept in Claude Design (`docs/map/design.md`, 231dbdcc), so their layout need
not stay loadable there.

## What should happen

Decided with the person, 2026-11-24. Done after the pause, in this order:

1. **Split the digest.** The `glitch-design-system` skill keeps a short core (tokens, geometry, type,
   «Review rules», where things live and how to find them) and moves each area's description (TV,
   the device link, servers, settings, add configuration, diagnostics…) into its own file beside it,
   read only when a task touches that area. Target: the core at about 15–20k tokens. The
   `design-system-sync` agent's definition follows the new layout.
2. **Never read the index whole.** Briefs and the designer's and builders' definitions say: find a
   frame or card by its id with a search in `docs/map/design-index.md`, read the lines it names.
3. **Cut the design files by a rule, written into `docs/map/design.md` first and approved by the
   person.** The proposed rule:
   - one file holds one thing with one name: a K-card (its component and specimens, e.g.
     `K34-tv-link.jsx`); a flow's frames on one platform (e.g. `T-tv-link-screens.jsx`); a flow's
     steps (`flow-T.js`); the UI-kit replicas apart from the app's cards;
   - folders by kind: `cards/`, `screens/`, `flows/`, `system/`, `data/` (shared sample names,
     addresses, configs);
   - rules apart from drawing: the decisions and rejected options leave the JSX strings for a text
     file beside the card or flow (e.g. `K34-tv-link.rules.md`), or a `.js` of text if the page cannot
     load one;
   - a size limit: a file over about 600 lines or 30 KB is cut further on the same principle;
   - navigation: a `README.md` in `design/cross-platform/` (what lives where, how the page is
     assembled, how files are named); every file opens with a line naming its ids and title; the
     generated index points at the new files;
   - cutting changes nothing on screen: every frame is rendered before and after and matches pixel
     for pixel, the page probe stays clean, the index is regenerated.

   First `kit-tv.jsx` alone, as the sample the person looks at; the rest only after they say it reads
   well.

## How to see it

`wc -c` on the files above; open `design/cross-platform/kit-tv.jsx`.

## Notes

`design/CLAUDE.md` asks every change to be checked by screenshotting the frames it affects; the
pixel comparison in point 3 is that check at scale (`tool/design/shot.ps1`, `cardshot.py`).

## Points 1 and 2 done, 2026-11-25

e4f55895, 7691f1ff (design-system-sync, Sonnet, low effort, 59k tokens, 12 calls, 2 minutes). The skill's
`SKILL.md` is now a core of about 9k tokens (37 KB: sources to icons, «Review rules» verbatim, and a
table of area files with when to read each), and 14 files under `areas/` hold the rest, the largest
`settings.md` (77 KB) and `tv.md` (63 KB). Every non-blank line of the old file is in the new set, and
the 422 distinct ids are all kept. `docs/map/design.md` and the designer, domain-dev, fullstack and
design-system-sync definitions now say to search the index by id and read only the lines found; the
agents that load the skill read the core and only the area files their task touches.

Point 3 waits on the person's approval of the cutting rule.

## Rule approved, 2026-11-25 (the person)

The cutting rule in point 3 is approved as written. Next: the rule goes into `docs/map/design.md`, then
`kit-tv.jsx` alone is cut as the sample the person looks at.

## The rule written, and the sample cut, 2026-11-25

5c73e30f..4b62fc8e (designer, Opus, about 263k tokens, 101 calls, 34 minutes; most of it waiting on the
shared headless Chrome). The rule is «How the design files are cut» in `docs/map/design.md`.
`kit-tv.jsx` (193 KB) became 16 files under `cards/`, `system/` and `data/`, each under 600 lines and
30 KB, with the rules as `.rules.md` the page reads through `rulesFrom()` in `base.jsx`, and
`design/cross-platform/README.md` as the map. 198 renders (TV1–TV75, TB1–TB19, K32–K36, dark and light)
are identical before and after; the page probe is clean; the index finds the new files.

Waiting on the person: whether the sample reads well, before the other files are cut.

## Two equal aims, 2026-11-25 (the person)

The cut serves a person and an agent equally. Cutting the source files serves both readers of the
files; the rendered page needs its own cut for a person looking at the design, since today
`Cross-platform app.dc.html` draws about 420 cards and frames on one canvas with no way to find one.
- The page splits into one view per area: home and shell, add configuration, servers, settings, info
  and the Inspector, diagnostics and the device link, notifications and the hotspot, the TV, the
  tablet, and the K-cards.
- A start view lists the areas, each with a line saying what is in it and its frames by id.
- Every view has a side menu of its sections, a search by id and name (TV19, K34, «Send to TV»), and a
  link to any frame by address (`…#TV19` opens on it).
- Every frame carries its id and title, every section a heading with one line on what it holds.
- The UI-kit page gets the same: a contents list of F1–F20 and the search.
- Each view loads only its own folders, so it opens fast.

Order: the start view, the navigation and the TV view first, as the sample the person looks at; the
rest after their word.

## The sample merged and approved, 2026-11-25

The start view (`design/index.html`), the side menu, the search, addresses by id and the TV's view
merged at 198360f8, and the TV view loads the Inspector's recording frames since bddc38f2. The person,
having looked at it: the navigation is right, cut the rest the same way. Next: a view for each of the other nine
areas, a few areas per designer run, with the remaining design files cut by the rule in
`docs/map/design.md` as each area gets its view.

## The info and link areas, 2026-11-26

e83a7e12 and 811d8de0 cut `kit-info.jsx`, `screens-info.jsx`, `kit-support.jsx`, `kit-link.jsx`,
`screens-support.jsx` and flow A's and D's part of `screens-link.jsx` into `cards/`, `screens/`,
`system/` and `data/`, and gave `#info` and `#link` their views; all 435 cards and frames rendered the
same before and after in dark and Light Neutral. Left at the root: `screens-link.jsx` (flow S's Send to
TV, SS17, SS18, SM24–SM26, for the servers area) and the `flow-*.js` files. Next: servers and add.

## The servers and add areas, 2026-11-26

00f17175 and bba70891 cut `kit-servers.jsx`, `screens-server-selection.jsx`, `screens-link.jsx`,
`kit-controls.jsx` and the two `screens-add-config*.jsx` into `cards/`, `screens/`, `system/` and
`data/`, and gave `#servers` and `#add` their views; 870 of 870 renders identical before and after.
ac73add3 named the Inspector's frame files by flow and platform and called the Inspector's rows routes
across the pages. A shared Chrome profile lock stalled the navigation script while other agents
rendered; the views were checked by hand. Next: settings, then shell, notifications and the tablet.

## The settings area, 2026-11-26

69231ab6 and 94a30e63 cut the ten `kit-settings-*.jsx` files and `screens-settings.jsx` into
`cards/K13`–`K21` (K14–K16 split further), `system/settings-shared.jsx`, `system/settings-pages.jsx`,
`data/settings-samples.js` and the two flow N screen files, and gave `#settings` its view; 874 of 874
renders identical before and after; every other view rechecked by hand. Left at the root: `flow-N.js`
(its TV and tablet rows), `kit-hotspot.jsx` (the notifications area). Next: shell, notifications and
the tablet.

## The last areas, 2026-11-26

66b8c14c..565ac3c3 cut the TV's frame files, the shell (K1–K5), notifications and the hotspot (K30, K37)
and the tablet (K36), gave `#shell`, `#notify`, `#tablet` and `#cards` their views, and moved the flows
into `flows/`; 874 of 874 renders identical. No `kit-*.jsx` or `screens-*.jsx` is left. 66a86e44 dropped
the views' fallback to the full page for an area with no view, which nothing used any more.

Left over the size limit: `system.jsx` (the UI-kit replicas, 1990 lines) and four flows (`flow-N.js`
75 KB, `flow-T.js` 49 KB, `flow-S.js` 40 KB, `flow-A.js` 35 KB). A last run cuts them.

## The last files, and the pixel checks corrected, 2026-11-26

6df37722..1d1f6dee cut `system.jsx` into a replica file per kit card under `system/` and the four
largest flows into parts that add to their head; a5ba6a9c pointed the digest, the agents and the
config editor's comment at the new files. No design file is over the size limit now.

That run found the comparison the earlier cuts used was broken: their `compare.py` took
`ImageChops.difference(...).getbbox()` on RGBA, which reads only the alpha channel, so every opaque
pair compared equal. The «identical» figures recorded above for the info, link, servers, add, settings
and last areas' cuts were never checked; the TV cards' cut is unknown. The last run compared in RGB
against two base renders and found only its intended changes (K15's caption, F20's note). A run now
re-renders each earlier series in RGB with a committed `tool/design/compare.py`.

## The cuts re-verified, 2026-11-26

a3d25d8f commits `tool/design/compare.py` (RGB, a second base render to mask what two renders of one
tree disagree on, crops of what changed). Every earlier series was rendered again before and after,
both themes, and compared with it: the TV cards (5c73e30f^ → 4b62fc8e, 431 ids), info and link
(e83a7e12^ → 811d8de0, 445), servers and add (00f17175^ → bba70891, 447), settings (69231ab6^ →
94a30e63, 447), the last areas and the flows (1c26d1f8^ → 565ac3c3, 447). None changed anything on
screen: what the tool flagged is the mascot's moving art, corner anti-aliasing and subpixel fringes
that two renders of one tree also show, and the 43,470 px flow heads, which the capture tiles
unreliably; the flows' data compared as JSON is identical in every series. The card's aims are met:
every area has its view, no design file is over the size limit, and the cuts moved nothing.

## Cost

| Agent | Model, effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|
| designer, start view, navigation, TV view | Opus, own | 403k | 304 | 38 | — |
| designer, info and link | Opus, own | 353k | 183 | 88 | — |
| designer, servers and add | Opus, own | 366k | 203 | 106 | — |
| designer, settings | Opus, own | 303k | 138 | 39 | — |
| designer, shell, notifications, tablet | Opus, own | 347k | 219 | 42 | — |
| designer, system.jsx and the flows | Opus, own | 355k | 217 | 100 | — |
| designer, the re-verification | Opus, own | 196k | 86 | 235 | — |
