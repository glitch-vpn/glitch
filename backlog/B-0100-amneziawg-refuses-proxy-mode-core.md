# B-0100: AmneziaWG refuses proxy mode in the core

Domain: vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0030
Milestone: B-0068 (M2)
Depends on: nothing
Size: S
Lands in: libglitchcore, then a new ref here

## What happens

The plugin refuses `proxyPort` for awg, but the core ignores it and still makes a TUN.

## What should happen

`EngineStart` refuses it too.

## Done

core main c6a607e: `HandleAwgStart` refuses a start carrying `proxyPort`, naming it, without touching a live session. Reviewed (style and core safety in one pass), findings fixed before the push.
