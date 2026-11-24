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
