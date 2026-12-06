# B-0670: The TV's confirmation has no frame for a transfer holding several servers

Domain: design, app-ui
Kind: idea
Weight: cosmetic
Found: 2026-12-06, the review of B-0648's code, `lib/features/home/presentation/link_confirm.dart` ~55-58
Related: B-0648, B-0574

## What happens
When what arrives on the TV (by Send to TV, or a link from outside) holds several servers, the shared confirmation
shows the count as a bare line. No frame draws that state; TV152–TV154 and TV85/TV86 draw one server or a subscription.

## What should happen
The pages draw the state (what the TV shows for several servers, with no secret on screen), the person approves it, and
the code follows.

## How to see it
Send to TV a server whose link text holds two links; the TV's confirmation shows the count.

## Notes
Rare: K38 sends one config at a time; several servers arrive only when one config's text holds several links.

## Drawn and approved, 2026-12-06
TV155 (seven servers arrived: the count on top, each server's name, protocol and address, no secret; Add in focus adds
them all) and TV156 (the D-pad on the last row, the count pinned), merged as proposals in `f23c40db5`; the person
approved them on 6 Dec 2026 (q122). Next: the code follows them in the shared confirmation.
