# B-0098: A failed ping run says why

Domain: vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0068 (M2)
Depends on: nothing
Size: S
Lands in: glitch_vpn_core_plugin, then a new ref here

## What happens

`measurePings` turns a core error into an empty list.

## What should happen

It throws with the core's error.

## Done

In `glitch_vpn_core_plugin` main, 2026-10-21 (d438d5a to 7310b8f, lane P1); the app follows when it pins the plugin (B-0087).
