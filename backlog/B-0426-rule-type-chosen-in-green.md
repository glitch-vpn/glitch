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
