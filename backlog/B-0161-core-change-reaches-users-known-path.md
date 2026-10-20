# B-0161: A core change reaches users on a known path

Domain: release, vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0076 (M10)
Depends on: B-0104
Size: S
Lands in: libglitchcore, glitch_vpn_core_plugin, then a new ref here

## What happens

A core change is a core tag, a plugin bump with its sha, an app ref bump and an app release, all by
hand.

## What should happen

A dependency bot for the engines in the core, a plugin bump job, and the release cadence written in
`docs/map/release.md`.

## Notes

Updating the core apart from the app is not possible on Play, which forbids downloading executable code.
