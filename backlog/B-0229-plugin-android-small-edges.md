# B-0229: The plugin's Android service has small edges after the tunnel work

Domain: vpn, platform
Kind: defect
Weight: cosmetic
Found: 2026-10-21, plugin lane P2 on the phone
Related: B-0101, B-0102, B-0103
Milestone: B-0068 (M2)
Size: S
Lands in: glitch_vpn_core_plugin

## What happens

- A pool of several `awg://` links gets 10.0.0.2/32 on the TUN: the core picks the link after the TUN
  exists (`lib/glitch_vpn_core.dart` `debugWgInterface` ~:786); needs the core to report the chosen
  link's addresses first, or to pick first.
- The notification's traffic reads ↓0 ↑0 under direct-all (`GlitchVpnService.kt` `refreshNativeStats`
  ~:313); byte units are fixed English (`humanBytes`).
- `_runSystemStart` has no unit test (`lib/glitch_vpn_core.dart` ~:580).
- `stopTunnel` has no live-tunnel guard and can start the service only to finalise it.
- The example's engine row overflows by 16 px on the phone.
- Not walked: IPv6 through a server with no IPv6 egress under normal DNS; the sticky-restart path (MIUI
  never restarted the service).

## What should happen

Each fixed or written down, as small changes.

2026-10-26, the build of B-0244: `GlitchVpnCorePluginTest.onMethodCall_getPlatformVersion_returnsExpectedValue` fails in `./gradlew :glitch_vpn_core:testDebugUnitTest` (before that change too; `Build.VERSION.RELEASE` is probably not stubbed in the JVM test). The example app's Logs card row overflows by 78 px on a 1080-wide phone.

2026-10-26, plugin 1554264, 315003b, 7ad5f67: the JVM unit tests construct the plugin (`unitTests.returnDefaultValues`), `_runSystemStart` has five tests through `@visibleForTesting` seams, the example's Logs controls wrap on a phone. Already fixed before: the notification counts direct traffic in the app's units, and `stopTunnel` no longer starts a stopped service. The 16 px engine row did not reproduce at idle. The awg pool address is B-0248. Left: IPv6 through a server with no IPv6 egress, and the sticky-restart path, both not walked.

## Done

Checked against plugin v0.2.6 (2026-10-28): every item is already fixed — the awg pool's TUN from the
picked link (7153b49), the notification's traffic from the app's uid counters and its byte units from the
app's texts (ec8df30), `_runSystemStart` tested (315003b, 1554264), `stopTunnel` finalising only a service
in the foreground. Not reproduced: the example's engine row overflow. Not walked: IPv6 through a server
without IPv6 egress under normal DNS, and the sticky restart (MIUI never restarted the service) — both
belong to the release walk (M12).
