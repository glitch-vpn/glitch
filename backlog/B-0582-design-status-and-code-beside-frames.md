# B-0582: The design says which frames are approved, finds its files itself, and shows the app beside each frame

Domain: design, repo
Kind: idea
Weight: gets in the way
Found: 2026-11-26, the person, after reading how Meta's Astryx design system is laid out
Related: B-0572, B-0574

## What happens

- **Approved and proposed frames look alike.** The pages hold approved frames and proposals side by
  side: B-0577's IM14, a proposal for Android's notification shade, sat among approved frames until
  the person turned it down. Neither a person nor an agent can tell from the pages which frames bind
  the code.
- **The views rely on a list kept by hand.** Which files each area's view loads is a list in
  `design/views/areas.js` (`view.files`). It drifts from the files: the TV view drew nothing for
  TV76–TV80 until the Inspector's recording files were added to it by hand (593a46e7).
- **The app and the frame live apart.** Whether the app draws a frame as the pages do is seen only by
  opening a golden PNG beside a render of the frame.

## What should happen

Three changes, in this order (the person, 2026-11-26), each taken from Astryx where it fits a design
that is drawn ahead of a Flutter app rather than shipped as a library:

1. **A status on every card and frame.** It is one of:
   - proposal — drawn for the person to look at;
   - approved — by the person, with the date;
   - built — in the code, with its golden.

   The views show it as a chip on the card or frame and can filter by it. The rule in
   `docs/map/design.md` says that only approved and built frames bind the code, and that a proposal
   is drawn for review. The coordinator sets approved when the person's answer is recorded on its
   card.
2. **The files say where they belong, and nothing lists them by hand.** Each design file's first line
   already names its ids. It names its area too, and the views' file lists are generated beside the
   index from what the files define and what each frame uses. `design_index.py` already knows the
   components each frame uses. `areas.js` keeps only the areas' names, lines and rows. This follows
   Astryx's rule of no catalog file: a manifest only points at folders.
3. **The app's golden beside each frame.** Under a frame in its view, the golden of the same state:
   the dark and a light theme, opening large on a click. Golden tests name the frame they draw, and a
   generated map from frame id to PNG feeds the view. `tool/design/serve.py` serves the goldens as
   well. A frame with no golden says so.

## How to see it

`python -I tool/design/serve.py`, then open `#info` or `#tv`.

## Notes

- **Existing frames.** A frame whose golden names it can be marked built. Every other frame starts
  unmarked, not approved: an approval the person did not give is not written down. The person may
  approve frames area by area from the views later.
- **Golden names.** The TV's goldens already carry the frame id (`tv_home_tv1`); most others do not
  (`inspector_idle_mobile`). Tagging the frame in the golden harness call is cheaper than renaming
  every PNG.
- **Later, not now.** A `tool/design/find.py <id>` that gives an agent, in one answer, the file and
  line, the rules, the frames, the code that cites the id and its goldens, built on the index. Astryx
  has a CLI and an MCP server for this; a script over the index is enough here.
- **Not taken from Astryx.** Its npm packages, StyleX and its CLI as a product: those serve a library
  given to others. Its typed `.doc.mjs` per component: the `.rules.md` files work, and the status can
  live in their head line.
- **When.** After B-0572 has cut the remaining areas, since every cut file gets its header line then.

## Card

Goal: A person and an agent can tell from the design which cards and frames bind the code, the views
find their files without a hand-kept list, and each frame shows the app's own image of it.
Out of scope: changing any drawing; the extension's pages; `tool/design/find.py` (later).
Domains: design and repo — `design/views/` (model, menu, viewer), the cards' `.rules.md` heads and the
flows' frame entries, `tool/design/design_index.py`, `tool/design/serve.py`, `docs/map/design.md`; the
golden harness in `test/` names the frame each golden draws (part 3).
Contract: one status per card and frame — `proposal`, `approved` (with the person's date), `built`
(with its golden) — written where the id is defined (a card's `.rules.md` head, a frame's entry in its
flow), read by the views and the index; an id with none reads as unmarked, never as approved.
Design: the views' chips and filter use the kit's F-cards (a chip, the K14 segmented control or the
menu's rows), as the menu does now.
Copy: the views' own Russian labels, as the menu's are.
Flows: none (the design's views).
Done when: part 1 — every card and frame can carry a status, the views show it as a chip and filter by
it, and `docs/map/design.md` says only approved and built ids bind the code; part 2 — `areas.js` keeps
only the areas' names, lines and rows, and every view's files are generated beside the index from what
the files define and the frames use, with every view still drawing every frame (checked by hand and
with `tool/design/compare.py`); part 3 — golden tests name the frame they draw, a generated map from id
to PNGs feeds the views, `serve.py` serves the goldens, and a frame with a golden is marked built. Each
part's index regenerated, the areas check passing.
Base: oss at the tip when each part starts.

## Part 1 done, 2026-11-26

08ad4cf3 (one status grammar read by the views and the index: `proposal [B-NNNN]`, `approved
YYYY-MM-DD B-NNNN`, `built <golden>`; a card's in its `.rules.md` head, a frame's in its flow entry;
chips in the views, a status filter in the side menu, the rule in `docs/map/design.md` *Status*),
8909f69b (113 marks, each citing the card that records the person's approval or the open review:
TV1–TV31, TV33, TV20, TV45–TV59, TV69–TV80, the device link's and scanner's frames, IM10–IM14, IP8–IP11;
K36 and TB1–TB17 as proposals; nothing built). The designer's definition marks new frames as proposals.

## Done

- `3f19ab95` generates the view script lists from first-line area headers, flow rows and component
  dependencies. The browser rendered 399 frame entries across all ten areas. `compare.py` found
  no pixel differences for TV76 and IM10.
- `07fb7c19` links 298 frame ids to 594 app PNGs. The generated status is built for those frames,
  and the flow entries retain their approval records. AP11 and AP12 have dark captures only.
  The viewer labels missing captures and opens each available PNG at full size on click.

The generator produced identical indexes on consecutive runs and found a new card, frame and dependency
in a test copy without a list edit. The areas check and Flutter analysis passed. Flutter ran 7,018 passing
tests with one existing conformance skip for the B-0025 profile-name fallback. Slang produced no content changes.

## Cost

Two workers tagged 85 TV and Info frames and 213 frames in the other areas. The style reviewer checked
both staged changes. Review findings on outdated comments, duplicate status selection and terminology
were resolved. The runner did not report per-agent token, tool call or duration totals.
