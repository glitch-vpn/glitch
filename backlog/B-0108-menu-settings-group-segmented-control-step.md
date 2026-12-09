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

## Card
Goal: F18 menu, F19 settings group, K14's segmented control and the Add rule wizard's step bars in
`lib/core/ui/`; `glitch_options_menu.dart` and the hand-built segments move to them.
Out of scope: The wizard itself (B-0125); settings screens (M6).
Domains: app-ui (`lib/core/ui/`, `glitch_options_menu.dart`, `routing_card_body.dart`'s segments).
Contract: none.
Design: UI-kit F18, F19, K14 and the step bars; replicas in `system.jsx` and `kit-settings-*.jsx`. The
pages win.
Copy: none.
Flows: UC-01, UC-02.
Done when: component goldens of each, every state; `flutter analyze` clean; `flutter test test/core
test/app test/features` green; screen goldens run and listed, not redrawn.
Base: oss at the commit that added this section.

## Done

bbf5f68 to bb7bfba, integrated with B-0060 (eb6c6f8 to ddac283), goldens b0b29ba's successor. Reviewed by a domain reviewer each, findings fixed before the merge; the goldens of every screen they moved were read before commit.
