# B-0103: The notification's words come from the app

Domain: vpn, platform
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0153
Milestone: B-0068 (M2)
Depends on: nothing
Size: S
Lands in: glitch_vpn_core_plugin, then a new ref here

## What happens

«Glitch VPN» is hard-coded in the plugin's notification, in four places, against its own no-branding
rule.

## What should happen

The title and texts arrive from the app on `connect()` and `updateNotification()`.
