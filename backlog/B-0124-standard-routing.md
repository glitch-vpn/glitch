# B-0124: Standard routing

Domain: app-ui, vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0072 (M6)
Depends on: B-0122
Size: L

## What happens

Routing is an advanced-only editor; there is no Standard depth.

## What should happen

K16 Standard (NS2): the toolbar, Routing mode, the Bypass and Block lists, presets, provider groups,
Priority, and «N more rules in Advanced mode». Standard never rewrites what it cannot show.

## Evidence

2026-10-21, B-0105: K17 turns the geo refresh into the F1 loader while it downloads; the screen still spins a `GradientRing` around a 40 secondary-icon and never sets `loading`.

2026-10-21, the golden pass after the shared components: `settings_routing_*` mobile: the descriptions under Catch All and Give my rules priority wrap to 2-4 lines; collapsed groups point their chevrons left, which F19 forbids.

2026-10-21: on the desktop shells the geo file card uses the phone's layout (refresh in the header, not beside the field); in the rule rows a 24 chip sits beside a delete button of about 26.
