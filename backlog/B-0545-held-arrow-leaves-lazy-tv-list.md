# B-0545: A held arrow leaves a lazy TV list, and the list cannot be entered again

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-24, the walk of TV split tunnelling on the stick and the review of its fix
Related: B-0469

## What happens

On a lazy TV list inside `TvScreen` — split tunnelling with «Hide system apps» off, Logs (312 lines),
and by the same build the Routing Inspector and Licences — holding ↑ or ↓ sends Android's key repeats
faster than frames. `TvScreen` steps through the stops in tree order, so when the row ahead is not built
yet the focus falls out of the list: to the way back, or into the lead. On split tunnelling → from the
lead then stops entering the list until the screen is reopened (a `FocusNode` keeps its last `context`
after its row is gone, so a stale node still reads as built). Measured on the stick (split tunnelling)
and in widget probes (Logs: 41 repeats from the newest line pass «Log level» to the way back).

A per-screen index walk was tried on split tunnelling (not merged): it fixed the reported case but left
the focus on an off-screen row after some bursts, handed it to the lead for a frame on a missed jump,
kept indexes that pointed at another app when the listing changed, and ticked the row a pending move left.

## What should happen

A held arrow walks a lazy TV list row by row and always ends on a row in view with its ring whole; it
never leaves the list except from its first row (↑ to what stands above, as each screen's design says);
→ or ← from a neighbouring column enters the list at the row last stood on if it is in view, else the
first row in view. OK acts only on the row the screen has drawn ringed.

## Notes

One mechanism, in `lib/core/ui/` beside `TvScreen` (`tv_screen.dart:37` claims "a lazy list loses no
row", which is not true today), used by every lazy TV list: split tunnelling, Logs, the Inspector,
Licences. The rows are keyed by the item's identity, not by index. Tests pump frames between repeats,
with rows of different heights (an app with «Moves from …» is taller), and bursts of 3–40 repeats per
frame.

## Card
Goal: A held arrow walks every lazy TV list row by row and ends on a row in view with its ring whole; it
leaves the list only from its first row, as the screen's design says; entering from a neighbouring
column lands on the row last stood on if it is in view, else the first row in view; OK acts only on the
row drawn ringed.
Out of scope: the lists' look; the non-lazy TV screens.
Domains: app-ui (`lib/core/ui/`: `tv_screen.dart`, `tv_focus.dart`; the lazy lists of split tunnelling,
Logs, the Routing Inspector and Licences).
Contract: one mechanism beside `TvScreen` — a lazy list of focus stops keyed by the item's identity — that
every lazy TV list uses in place of its own walking; `TvScreen`'s tree-order stepping stays for the
screens' fixed stops. Write it in `docs/map/app-ui.md`, and correct `tv_screen.dart:37`'s claim.
Design: none new; each screen's frames say where ↑ from the first row goes (TV60 split tunnelling: the
way back; TV32 Logs: the level row; TV36 the Inspector's tabs; TV40 Licences).
Copy: none.
Flows: on the stick: split tunnelling with «Hide system apps» off, Logs with a few hundred lines — hold ↓
and ↑ for several seconds each; the focus stays in the list and in view; ← then → returns to the row.
Done when: widget tests for each list that pump frames between repeats, with bursts of 3–40 repeats per
frame and rows of different heights, assert the focus stays in the list and in view, and fail on today's
code; a tick or OK during a burst acts on the row drawn ringed; a listing that changes under the focus
keeps it on the same item; `flutter analyze` clean; the tests `tool/areas.dart` names pass,
`tv_arrows_test.dart` too; `--check` passes; the style-reviewer run.
Base: oss at the commit that adds this card (the brief names it).

## Merged, 2026-11-24

6e930675..6365b85a.
- **The walk.** `TvLazyWalk` (`lib/core/ui/tv_lazy_list.dart`) walks every lazy TV list by the item's
  identity. A press moves a heading; the focus follows once the row is laid out, read from the render
  object. `TvLazyAnchor` holds the focus while the list catches up and is out of the semantics tree. One
  reveal runs at a time.
- **Rows.** `TvLazyRow` swallows OK until its ring is drawn, and `TvSettingsRow.lazy` is the one row look
  for a settings list. `TvLayout.lazyClearBelow` is the one clearance above the fade.
- **`TvScreen`** counts a walk as one stop and enters it at the row last stood on if it is in view, else
  the first row in view.
- **When a move is dropped.** A pending move is dropped once the focus goes elsewhere: ←, a dialog or a
  toast.
- **Where it runs.** Split tunnelling, Logs, the Routing Inspector and Licences.

Tests pump frames between repeats, bursts of 1–40, with rows of two heights; each list's test failed on
the old code, and so did those for ← mid-chase, a dialog, a toast and the anchor's semantics. The earlier
reviewer's 123 probes pass. The whole suite passed (6400).
- Left: TV Home's server list and diagnostics' list use lazy rows with tree-order stepping too, and were
  not checked (B-0546).
- Cost: domain-dev (Sonnet), about 381k tokens, 162 tool calls, 44 minutes; domain-reviewer (Opus, high),
  about 335k, 57 calls, 12 minutes, two blocking findings; fullstack (Sonnet, the fix round in a fresh
  agent), about 164k, 65 calls, 14 minutes.

## Walked on the stick, 2026-11-24

qa, oss 509fd5b8. Passed:
- held ↓ (3–8 s) and held ↑ from the middle end on a row in view with its ring whole: split
  tunnelling 8 of 8, Licences 6 of 6;
- ← to the lead and → back returns to the row last stood on, 6 of 6;
- ← during a held ↓ keeps the focus on the lead, 4 of 4;
- OK ticks only the ringed row.

Failed, sent to a fix run on a branch of its own:
- a held ↑ until the top sometimes leaves for the way back while the first row is out of view and was
  never ringed: split tunnelling 2 of 11, Licences 1 of 4;
- reaching the top does not always bring what stands above the first row into view (Licences' GPL note
  and heading, split tunnelling's «Choose apps»).

Logs held only 2–3 lines without a connection, so it was not walked.
- Cost: qa (Opus, medium), about 245k tokens, 175 tool calls, 32 minutes.

## The top edge fixed, 2026-11-24

6483a6e8: the walk counts itself on the first row only with no move pending, the first row focused and
laid out, and the scroll view at its top. ↑ leaves the list only then. A first row reached scrolls the
view to its top, so what stands above it comes into view. Tests with a header above row 0 failed first
(the header hidden; a ↑ before the first row was scrolled to left the list). The device's held-↑ leave
was not reproduced in a widget test as such; a walk confirms it. The whole suite passed (6405).
- Cost: fullstack (Sonnet), about 35k tokens for this round, 33 calls, 9 minutes.

## The top edge walked on the stick, 2026-11-24

qa, oss a7cef6fd. Split tunnelling with «Hide system apps» off, 12 of 12: every held ↑ left for the way
back with the first row and «Choose apps» in view, in the first frame on the way back, and the next entry
landed on the first row. Licences, 6 of 6 that reached the top: the GPL note, the link and «App / Glitch
VPN» in view. Seen in passing: during a fast held ↑ a moving row's ring is clipped by the list's top edge
for a frame; every row the focus rests on has a whole ring.
- Cost: qa (Opus, medium), one walk.
