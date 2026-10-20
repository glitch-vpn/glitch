# B-0190: A Linux desktop client

Domain: vpn, platform, release
Kind: idea
Weight: gets in the way
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0078 (After v1)
Depends on: nothing
Size: L
Lands in: libglitchcore, glitch_vpn_core_plugin, then a new ref here

## What happens

The app runs on Android and Windows only.

## What should happen

A Linux desktop client, after v1. It needs the core's Linux build, the plugin's `linux/` folder, TUN and
its permissions, and the tray. This card is the parent of its units once they are cut.

## Notes

This machine has WSL2 to build and try it.
