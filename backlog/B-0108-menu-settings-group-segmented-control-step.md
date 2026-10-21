# B-0108: The menu, the settings group, the segmented control and the step indicator

Domain: app-ui
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0069 (M3)
Depends on: B-0018, B-0019
Size: M

## What happens

None of them exists as the pages draw it.

## What should happen

F18 menu, F19 settings group, K14's segmented control and the Add rule wizard's step bars in
`lib/core/ui/`, with goldens.

## Evidence

2026-10-21, the golden pass after B-0018/B-0019: `provider_card_menu_open.png`, `balancer_menu_open.png`: the menu's ring is blue-tinted rather than `border`, items are divided, and the chosen item in the balancer menu is a green fill with no trailing check (F18).
