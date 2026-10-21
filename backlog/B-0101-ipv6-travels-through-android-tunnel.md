# B-0101: IPv6 travels through the Android tunnel

Domain: vpn, platform
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0068 (M2)
Depends on: nothing
Size: M
Lands in: glitch_vpn_core_plugin, libglitchcore, then a new ref here

## What happens

The Android VpnService allows only `AF_INET` with `0.0.0.0/0`, so IPv6 is blocked rather than tunnelled,
whatever «Disable IPv6» says (inferred from `GlitchVpnService.kt:371-388`).

## What should happen

A v6 address and `::/0` when the engine has one and `disableIPv6` is off.

## Notes

Walk it on the phone before building.

## Done

plugin main e77b6fb: IPv6 travels through the Android tunnel on xray, mihomo and awg unless disabled; measured `curl -6` 204 on the phone. Reviewed per commit with the plugin's own style and contract reviewers. The app follows on the pin (B-0087).
