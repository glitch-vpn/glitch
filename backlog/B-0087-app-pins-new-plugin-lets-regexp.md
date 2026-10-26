# B-0087: The app pins the new plugin and lets a regexp hold a comma

Domain: vpn, data
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0013
Milestone: B-0067 (M1)
Depends on: B-0104
Size: S

## What happens

`isWellFormedMatcher` (`lib/data/sources/rule_values.dart`) refuses `,` in a `regexp`, because the
pinned plugin splits a single tier on commas.

## What should happen

The app pins the plugin tag from B-0104, drops `,` from the refusal, and a test shows a `{2,5}`
quantifier blocks what it names.

## Evidence

2026-10-21, plugin lane P1 (branch `p1/contract`), what the app follows on the bump: `connect()` throws a `PlatformException` with a code (`BUSY`, `ENGINE_NOT_IN_BUILD`, `UNSUPPORTED_STRATEGY`, `UNSUPPORTED_DOMAIN_STRATEGY`, `RELATIVE_GEO_PATH`, `PROXY_NOT_SUPPORTED`, `ELEVATION_REQUIRED`, plus the existing prepare and start codes); `measurePings` throws `PING_FAILED` when the core refuses a run, uncaught today at `home_notifier.dart:449` → `home_screen.dart:494`; `CoreVersions` fields are nullable and carry `mihomo`, `getCoreVersions()` never throws; `VpnLog` carries `at`, `level` (`VpnLogLevel`) and `component`, `emit` takes a `VpnLog`, the channel's value is nullable, and lines are no longer deduplicated; `VpnConnEvent.at` is the core's time; a single routing tier goes out as `routingTiers`, so the app's `regexp` comma refusal can go; the app's `NEEDS_PERMISSION` mapping is dead.

On the bump: cherry-pick `hold/b0220-regexp-comma` (B-0220), and correct `docs/map/vpn.md` (~line 201, «A single tier is comma-joined») which still says `isWellFormedMatcher` refuses a comma in a regexp.

2026-10-21, core lane B: level strings are `debug`, `info`, `warn`, `error`, `fatal`; far more lines arrive while an engine starts at verbosity 2; xray's addresses arrive masked (`127.0.*.*:port`); quoted links arrive as `vless://[redacted]`; mihomo rx/tx drop direct traffic and restart at zero each session; mihomo inspector rows carry `inbound` and there are `status: rejected` rows; the status sink must never block. The plugin's example app should show the new inspector fields (lane P3).

2026-10-21, plugin lane P2: every connect takes `notification: VpnNotificationTexts(title, channel, connecting, connected, disconnecting, disconnectAction)` from slang in six locales (`title` is also the session name in the system's VPN settings); `updateNotification({VpnNotificationTexts? texts, String? countryLine})`; `configure()` lost the disconnect-notification texts; new refusal `NO_TUNNEL_ADDRESS`; IPv6 is tunnelled on Android unless `VpnRouting.disableIPv6`, and awg reads only that switch from `routing`, so `routing_rules_service.dart` must pass `VpnRouting(disableIPv6: ...)` for awg too. B-0102: the app registers `GlitchVpnCore.registerSystemStartHandler(onVpnSystemStart)` at every startup after `initialize()`, a `@pragma('vm:entry-point')` top-level function that configures, reads the last selection from the app's own storage and connects; `GlitchVpnCore.alwaysOn()` reports the switches while a tunnel runs. The app's storage has not been walked in a headless isolate.

2026-10-21, core lane E: on xray a VLESS, Trojan or VMess link with TLS and any skip-verification spelling is refused, as is kcp, h2 (`type=http`), quic, a TCP HTTP header or an unknown security; one refused link fails the whole xray pool. `engine_support.dart` sends skip-verification links to mihomo (which carries them once lane E's mihomo commit lands) and keeps unmapped transports out of xray pools.

2026-10-21, plugin lane P3: `VpnNotificationTexts` gains a required `byteUnits: VpnByteUnits(bytes, kilobytes, megabytes, gigabytes, terabytes)`; `VpnLogLevel` is `{debug, info, warn, error, fatal}` and `fromCore` matches only those names; a connect with no `geoAssetsDir` works for mihomo on Android (the plugin sets the engine's home at `initialize()`), though geo rules still need the directory.

## Card
Goal: The app runs on plugin v0.2.0 (core v0.2.0) and follows every change of its contract; a regexp
rule may hold a comma.
Out of scope: B-0184, B-0191, B-0193 (after this, cards of their own); the connection inspector's new
fields on screen (B-0063); B-0102's headless-isolate walk beyond what Done when names.
Domains: vpn — `pubspec.yaml:28-31` pins `ref: v0.2.0`; the adapter follows the Evidence list above
(connect error codes, `measurePings` throwing `PING_FAILED` caught where `home_notifier.dart` measures,
nullable `CoreVersions` with `mihomo`, `VpnLog` with `at`/`level`/`component` and no dedup,
`VpnConnEvent.at`, `routingTiers`, `VpnNotificationTexts` with `byteUnits` from the existing
`notification.*` and `notification.units.*` keys, `updateNotification`, `NO_TUNNEL_ADDRESS`,
`VpnRouting(disableIPv6:)` passed for awg too, `registerSystemStartHandler` at startup, the dead
`NEEDS_PERMISSION` mapping removed, `engine_support.dart` sending skip-verification links to mihomo);
data — the `regexp` comma refusal goes: `hold/b0220-regexp-comma` (3754653) is the change, but oss has
since deleted `MatcherFault.regexpSpace` and its string, so apply its intent by hand rather than
cherry-picking blind; `docs/map/vpn.md` ~line 201 («A single tier is comma-joined») corrected.
Contract: the plugin's public API at tag v0.2.0 (pub cache `glitch_vpn_core_plugin-<ref>` after
`flutter pub get`).
Design: none. Copy: none (the notification strings exist).
Done when: `flutter pub get` resolves v0.2.0; `flutter analyze` clean; the area tests of every changed
file green, with a test that a `{2,5}` regexp blocks what it names; `flutter build apk --debug` and
`flutter build windows --debug` succeed and download the v0.2.0 core; the debug app on the phone
connects through the live subscription on xray and on mihomo and disconnects cleanly, and the
notification counts in the locale's units; delete `hold/b0220-regexp-comma` after.
Base: oss at 39868b0

## Done

c500809, 3e00212, d194de3, fa4e512: the app pins plugin v0.2.0 (core v0.2.0) and follows its contract: connect codes, `PING_FAILED`, `VpnLog`, `routingTiers`, the notification texts with units, `disableIPv6` for awg, the system-start handler, skip-verify and unmapped transports kept off xray, the notification permission asked before a connect (a refusal is not reported by the plugin, so the tunnel connects without the notification); a regexp may hold a comma, and a space beside it has its own reason. Walked on the phone on xray: traffic, DNS, IPv6 exit, the counter in RU and EN units, ping, the regexp rule. mihomo not walked: the app has no engine control yet (B-0059).
