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
