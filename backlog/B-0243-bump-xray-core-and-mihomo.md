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

## Done

core b9215e4, 7f10075, 1bf79c1, 0e9b5e8, fe503f2, 6a72e27 (v0.2.1); plugin 0c9f4ab (v0.2.1); app bcba640, 77734b5. mihomo v1.19.33 and xray-core v26.10.21 on Go 1.27.3; the core refuses on xray a VLESS link with neither TLS nor REALITY to a public address, a Shadowsocks method outside the AEAD and 2022 list and a VMess cipher none or zero, and the app keeps such links off xray under auto; SIP002 Shadowsocks links read on xray; xray compositions are GPL-free now and CI guards it; xray's built-in root CAs are kept (a server on a private CA pins with pcs); the Android link passes -checklinkname=0 for anet, as xray's releases do. Walked on the phone: the plugin example on xray and mihomo (tcp and xhttp, IPv4 and IPv6, quick cycles), and the app on xray.
