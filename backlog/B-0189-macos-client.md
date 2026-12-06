# B-0189: A macOS client

Domain: vpn, platform
Kind: idea
Weight: gets in the way
Found: 2026-10-20, the v1 implementation plan
Related: B-0180
Milestone: after v1 (the person, 2026-12-06: Linux and macOS come after the release; on 2026-11-30 they had called it «an important platform» for v1)
Depends on: nothing
Size: L
Lands in: glitch_vpn_core_plugin, libglitchcore, then a new ref here

## What happens

The plugin's macOS folder is a stub; the core has no Network Extension glue.

## What should happen

A macOS client, after v1.

## Moved to v1.1
The person, 2026-12-03: v1 ships on Android, Android TV and Windows; this client follows in v1.1 (a new platform: the core's build, the tunnel's privileges, packaging, and on macOS the Network Extension with a paid developer account, notarisation and the user's approval of a system extension).
