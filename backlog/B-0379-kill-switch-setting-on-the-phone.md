# B-0379: A user finds the kill switch in the app on the phone

Domain: design, app-ui, platform, copy
Kind: idea
Weight: blocks a release
Found: 2026-11-06, the person's walk of the phone build
Related: B-0186, B-0187, B-0152, B-0179, B-0188

## What happens

Settings has no kill switch row, on the phone or anywhere. The cards that exist cover the row on the
pages (B-0186), the Windows switch (B-0187, B-0179, B-0188) and Android's system-side always-on and
«Block connections without VPN» starting the service (B-0152, done); none of them puts a setting or a
word about it in the phone's Settings.

## What should happen

The phone's Settings › Connection has a kill switch row that says whether traffic is held when the VPN
is down. What the row does on Android is for design to settle with the platform's limits in mind: an
app cannot switch the system's lockdown on itself, only the user can, in the system's VPN settings.

## How to see it

Phone, Settings: CONNECTION lists HWID, IPv6, UDP, TLS fingerprint, balancer strategies, background
downloads and Updates, and no kill switch.

## Evidence

2026-11-06, d3c7fce1 on `app.glitch.vpn.debug`; `grep -i kill` over `lib/` (not the generated files) hits
three files (`routing_rules_service.dart`, `app_database.dart`, `payload_limit.dart`), none of them a
setting or a screen. `docs/map/` mentions the kill switch only for provider profiles (`data.md`) and the
Windows run (`docs/qa/agent-flows.md`, AF-05).

## Notes

Recalled, not checked against the SDK: `VpnService.isAlwaysOn()` and `isLockdownEnabled()` exist from
API 29 and tell the service whether the system holds it, which would let the row show the state; and
`Settings.ACTION_VPN_SETTINGS` opens the page where the user turns it on. Whether the row also covers
the Windows switch is B-0186's design question; the person's word is that the setting is missing, on
the phone included.

## Done, 2026-11-11

a27e15c2, 56ca6b50 (rebased): the row reads the plugin's `alwaysOn()`, which answers only while the tunnel is up (Android 10+); with the tunnel down the row draws no value — decided by the coordinator, since Android tells an app nothing then and «Off» would be a guess. Walked on d3c7fce1: Off, On with lockdown, Off again, no value disconnected, the tap opens Android's VPN settings.
