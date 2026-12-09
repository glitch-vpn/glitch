# B-0102: A system start or always-on never leaves a tunnel with no engine

Domain: vpn, platform
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0152
Milestone: B-0068 (M2)
Depends on: nothing
Size: M
Lands in: glitch_vpn_core_plugin, then a new ref here

## What happens

A start with no session (always-on, the system starting the service) falls through to
`handleActionStart` with no engine.

## What should happen

The service asks the app's headless entry for the last selection and connects, or stops cleanly; it
reports always-on and lockdown to the app.

## Done

plugin main 54962de: A system or always-on start hands off to an app handler (headless if no UI) or stops; measured with always-on and lockdown on the phone. Reviewed per commit with the plugin's own style and contract reviewers. The app follows on the pin (B-0087).
