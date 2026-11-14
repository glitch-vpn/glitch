# B-0151: Android's permission, consent and battery paths

Domain: platform, app-ui, copy
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0042
Milestone: B-0075 (M11)
Depends on: nothing
Size: M

## What happens

The notification permission and VPN consent come only through `connect()`; there is no
battery-optimisation request.

## What should happen

The notification permission, the VPN consent, the battery-optimisation request and MIUI's own, each
walked on the phone. The pages do not draw them yet: they go to the design through the coordinator
first.
