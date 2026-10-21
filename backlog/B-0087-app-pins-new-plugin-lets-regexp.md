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
