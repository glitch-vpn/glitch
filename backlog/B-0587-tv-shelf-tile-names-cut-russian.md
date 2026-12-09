# B-0587: The TV shelf's tiles cut short Russian names until focused

Domain: app-ui, design
Kind: defect
Weight: cosmetic
Found: 2026-11-26, the walk of B-0586 on the Mi TV Stick
Related: B-0586, B-0566, B-0469, B-0590

## What happens

On Home in Russian the shelf's tiles draw «Избранн…» (Favourites, with its star and the selection's
check) and «Все провай…» (Auto's second line) until the focus reaches them and the name runs. A word as
short as «Избранное» should not need to run. B-0586 made Tektur's and Fira's Medium roles draw at 500,
a little wider than the Regular the app drew before, which may have made it worse; not compared with
the commit before.

## What should happen

A shelf tile's name fits in every shipped locale for the names the app itself writes (Favourites, Auto,
All providers), and only a name from data runs under the focus.

## How to see it

The stick in Russian, Home. B-0586's walk: `qa-type/t-home2.png` in that run's scratch.

## Notes

Design first: K33's tile — its width, what the star and the check take, and whether the app's own names
get a shorter form or the tile more room.

## Card

Goal: Approve the K33 shelf layout where the built-in labels fit in every shipped locale, and
review the compact Auto controls on TV, phone, desktop and tablet.
Out of scope: Flutter, golden tests, translations and approval of the proposal.
Domains: design and app-ui. This iteration draws review frames in the TV view from the K33 Home shelf.
The app-ui implementation follows the person's approval.
Contract: K33's existing shelf tile and the existing Auto controls in K10–K12, K33 and K36.
An Auto control selects its pool. The TV refresh and ping buttons act on that pool from the
same line, with separate focus stops.
Design: TV81–TV83 on K32's 960 × 540 stage, with F1 icon buttons beside Auto. K39 shows the
Auto controls on phone, desktop simple, desktop advanced and tablet without a strategy subtitle.
Copy: Existing shelf labels and accessible action names.
Flows: none (design review).
Done when: The proposed frames and card are linked for review, are marked `proposal B-0587`, and
render in dark and light. Confirm the built-in shelf labels fit in every locale, and the TV action
icons stay outside Auto's selection and focus outline.
Base: oss at aa871c2f.

## Initial shelf proposal

- **TV81** — Russian shelf with the D-pad on the mascot. The Auto caption and the selected Favourites
  title are readable beside their icons, the check and the ping.
- **TV82** — The D-pad is on a long subscription name mid-marquee. The head shows the full name.

Use 172 × 72 tiles with 12 horizontal and 8 vertical padding. The Auto caption can wrap onto a second
line with the ping beside it. Only long data-derived titles run on focus. The default manual group
name is an app label, while a name chosen by the user is data.

Both proposals were rendered in dark and neutral light. All six locales fit with the selection check
present, including the default manual group. TV82 keeps the full ring inside the TV safe area.

## Review revision, 2026-11-27

In the TV provider pane, refresh and ping use F1 icon buttons at the right of Auto, on the same
line. Auto, refresh and ping are independent controls. Favourites offers only ping. The header
uses its width for the provider name and facts.

Auto controls omit the strategy subtitle across shells. Advanced settings show each engine's
strategy. The shelf's `All providers` caption identifies the scope, and the latency readout
remains a value on Auto.

- **TV81** shows the Auto and ping controls for Favourites.
- **TV82** shows both action icons for a subscription and its long name in one header line.
- **TV83** shows the ping icon focused while Auto remains selected.
- **K39** shows the phone, desktop simple, desktop advanced and tablet Auto controls.

Chrome checks in both themes confirmed the action icons sit on the same line as Auto with
independent focus and that the four K39 specimens omit the strategy subtitle.

## Approved for implementation, 2026-11-27

The person approved TV81–TV83 and K39. The TV shelf uses 172 × 72 tiles and keeps built-in names
stationary. Auto's shelf caption can wrap to two lines. The default manual group name counts as
built-in, and a renamed group label comes from data.

On TV Home the open pool's Auto has no strategy subtitle. Refresh and ping sit to its right with
their own D-pad focus stops. Favourites and manual groups offer ping alone. The existing refresh,
ping and Auto actions keep their targets, loading state and accessible names. Focus can enter
the Auto row from the shelf and return from its action buttons. Other Auto selection rows use the
single-line treatment in K39. Engine strategy settings, latency and independent excluded-server
rows keep their own roles.

Verify the layouts and the D-pad path with targeted widget tests, the affected goldens, and a
live walk of TV Home. Walk AF-01/shells with an extra check of simple and advanced server selection.

## Done

`07516166`, `3d24691f` and `3f9c00de` record the shelf proposal, the compact Auto design and approval.
`8ed26518` implements the approved controls and adds TV81–TV83 captures in four themes. The catalog
links the dark and light captures. The design server returned all twelve PNGs, and the catalog
generator reproduced the checked-in index. The locale test measured shelf labels in all six locales.
Reviewed 204 new and updated goldens.

The Russian Mi TV Stick build showed Favourites and All providers in full. The D-pad reached
the refresh and ping icons separately, and the shelf folded when focus entered the server list. Windows
AF-01/shells covered Home, Settings and server choice in both modes and Info in advanced mode.
The window sizes matched the app-ui map and the rail widths matched K2. B-0590 records the
walkthrough's outdated rail and Info expectations. The simple picker and advanced table both
chose the single-line Auto.

Flutter passed 7,035 tests with the existing B-0025 conformance skip. Flutter analysis and the
areas check passed. Slang reproduced the checked-in translations.

## Cost

Design agents and three app builders worked on the frames, shelf, TV actions and shared Auto.
The domain review found no blockers. The style review found four divergences and one duplicate,
which were resolved before the merge. QA independently reviewed the live captures and the linked
PNGs. The runner did not report per-agent token counts, tool calls or durations.

## Center the TV action glyphs

`8180cc24` carries the button's layout constraints through the focus ring to its content. The
refresh and ping glyphs and their focus rings share a center in TV81–TV83. The D-pad regression
test measures each focused glyph and ring against the action's bounds. The changes in 84 goldens
are confined to the two glyphs.

On the Mi TV Stick, the center of each focused glyph aligned with its ring within half a physical
pixel. The domain and style reviews passed.

## Share the TV pool pane and approved layouts across design frames

K33 composes the heading, Auto and pool actions for TV Home in `TvPoolPane`, applies the 172 × 72
shelf tiles across every TV frame, and keeps the K33 action specimen free of stray list columns.
K10–K12 use K39's single-line Auto across every picker and table frame without temporary feature
flags, and the TV and servers design digests reflect the unified layout. `design_index.py`
rebuilt the index and `probe_page.py` reported all 441 cards and frames clean.

## Independent review, 2026-11-30

The coordinator's own review of 8ed26518 and 8180cc24 found no blocking defect; the whole suite on oss
passed (7035). Its follow-ups merged: 8fc764b4 (the docs, the digest, the design's flows and K14/K32
rules no longer describe the removed Auto strategy caption), 4b259aa8 (`TvSpot.inPane`,
`TvLayout.stripTabMaxWidth`, the unused `onPickAuto` gone), 3a81416e (TV82 and TV83 goldens on the
Russian shelf as the frames draw them; TV35's pump lands on its tile). The whole suite passed again
(7035).
