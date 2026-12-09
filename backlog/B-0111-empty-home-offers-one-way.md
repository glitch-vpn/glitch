# B-0111: An empty home offers one way in

Domain: app-ui
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0070 (M4)
Depends on: B-0069
Size: S

## What happens

An empty home draws the old connect section.

## What should happen

K3: the dimmed mascot and one way to add, with no status bar (AS0, AP0, AM0).

## Evidence

2026-10-21, the review of B-0105: K3's EmptyState draws one primary «Add Subscription»; `no_servers_card.dart:66-84` draws three secondary-icon buttons.

2026-10-21, the golden pass after the shared components: `screen_mobile-empty_*`: the floating navigation pill covers the lower half of the empty state's three buttons.

## Done

25c3407: K3 empty state, the dimmed mascot and one primary «Add configuration», no status bar; `no_servers_card.dart` deleted.
