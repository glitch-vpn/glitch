# B-0243: The core's xray-core and mihomo are behind their latest releases

Domain: vpn
Kind: debt
Weight: gets in the way
Found: 2026-10-26, the person asked; core go.mod at 384818f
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

core 4854bd4, 44429a9, 3afff45, 7792e5d, dc23e48, 7396008 (v0.2.1); plugin b614f21 (v0.2.1); app 1844b6f, 41a93b9. mihomo v1.19.33 and xray-core v26.10.21 on Go 1.27.3; the core refuses on xray a VLESS link with neither TLS nor REALITY to a public address, a Shadowsocks method outside the AEAD and 2022 list and a VMess cipher none or zero, and the app keeps such links off xray under auto; SIP002 Shadowsocks links read on xray; xray compositions are GPL-free now and CI guards it; xray's built-in root CAs are kept (a server on a private CA pins with pcs); the Android link passes -checklinkname=0 for anet, as xray's releases do. Walked on the phone: the plugin example on xray and mihomo (tcp and xhttp, IPv4 and IPv6, quick cycles), and the app on xray.
