# B-0089: The core's versions never throw, and include mihomo's

Domain: vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0058
Milestone: B-0068 (M2)
Depends on: nothing
Size: S
Lands in: glitch_vpn_core_plugin, then a new ref here

## What happens

`getCoreVersions()` calls `initialize()` outside its try, so when the library does not load an `Error`
escapes its caller; `CoreVersions` has no mihomo field.

## What should happen

`initialize()` runs inside the try; `CoreVersions` gains `mihomo`; each field is null for an engine not
in the build, rather than the string `unknown`.

## Notes

NS7 and NP7 draw Mihomo with no version, so those frames change: a design note through the coordinator.

## Done

In `glitch_vpn_core_plugin` main, 2026-10-21 (d438d5a to 7310b8f, lane P1); the app follows when it pins the plugin (B-0087).
