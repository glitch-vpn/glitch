# B-0104: Release core v0.2.0 and a tagged plugin

Domain: vpn, release
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0068 (M2)
Depends on: every other card of B-0068
Size: S
Lands in: libglitchcore, glitch_vpn_core_plugin, then a new ref here

## What happens

The plugin has no version of its own (`0.0.1`, pinned by commit); the core's README claims VMess; the
plugin's Getting-Started pins `v0.1.1`.

## What should happen

A core tag `v0.2.0` and a plugin tag carrying every card of B-0068, with the plugin's
`libglitchcore_version` and sha; both pages corrected; the plugin tagged at every core bump from then
on.
