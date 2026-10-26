# B-0243: The core's xray-core and mihomo are behind their latest releases

Domain: vpn
Kind: debt
Weight: gets in the way
Found: 2026-10-26, the person asked; core go.mod at 6e53a1f
Related: B-0196, B-0223
Milestone: B-0068 (M2)
Lands in: libglitchcore, then glitch_vpn_core_plugin (new ref), then this app

## What happens

The core pins `github.com/xtls/xray-core v1.260327.0` (March 2026) while Xray-core's latest release is
v26.10.21 (2026-10-21), and `github.com/metacubex/mihomo v1.19.32` while v1.19.33 is out. AmneziaWG
(`amnezia-vpn/amneziawg-go/v3 v3.1.20260828`) is at its newest tag.

## What should happen

Both engines at their latest release, the core's own adaptations to what changed (config fields,
deprecations, refused options such as B-0223's allowInsecure cutoff), every composition building, the
tests and the smoke suite green, a TUN walk on the phone, then a core tag and the plugin and app pins.
