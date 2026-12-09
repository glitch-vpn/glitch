# B-0426: The chosen rule type is marked in green, and its frame is no longer cut

Domain: design, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-14, the person (NM24–NM26)
Milestone: B-0401 (M9)

## What happens

The rule type chips (`RuleTypeChoices`, K16 and K21) draw the chosen type as an F1 primary and the others as
secondaries; on the phone's frames NM24–NM26 the chosen chip's frame is cut.

## What should happen

The person, 2026-11-14: the chosen type is marked as the chosen item is elsewhere in the app — a green
(`accent-green`) ring and green text — not as a primary button; nothing of it is cut. The pages first (K16,
K21, every frame that draws `RuleTypeChoices`), then the code.

## Done

9cd54f82 marks the chosen rule type in picked green (fill, ring and text, `GlitchPicked`, the pages' `PICKED`) in
its own box so the ring is not cut; 52ff8e9a, b528283c and 3e982921 give the sheet's and the drawer's body room
for a focused field's ring on every side through one `GlitchFocusRing.roomForSlivers`, the sheet out of the
gaps round its body, the drawer over its header's and footer's padding, and keep the sheet's fade at 36 over
the content; 7f2ae8d7 writes the rule Action «server» as a product word in six locales; 81e5a2c9 and
5f1eb140 carry it into the F6 replica and the digest; e2f218f4 and 2cd75470 redraw the goldens. The
redrawn sheet and drawer goldens differ from the base by a row of edge pixels where a ring used to be cut.
