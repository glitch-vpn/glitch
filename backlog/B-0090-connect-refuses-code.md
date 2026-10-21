# B-0090: `connect()` refuses with a code

Domain: vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0059, B-0064
Milestone: B-0068 (M2)
Depends on: nothing
Size: S
Lands in: glitch_vpn_core_plugin, then a new ref here

## What happens

`connect()` reports a refusal (busy, an engine not in the build, an unknown strategy) only as a status
event and returns normally; a call while connecting or connected returns silently
(`glitch_vpn_core.dart:757-768`).

## What should happen

It throws a `PlatformException` with a code, beside the status it already emits: `BUSY`,
`ENGINE_NOT_IN_BUILD`, `UNSUPPORTED_STRATEGY`, `UNSUPPORTED_DOMAIN_STRATEGY`, `RELATIVE_GEO_PATH`,
`PROXY_NOT_SUPPORTED`. B-0059's second trap and diagnostics' per-server outcome (B-0064) read it.

## Done

In `glitch_vpn_core_plugin` main, 2026-10-21 (d438d5a to 7310b8f, lane P1); the app follows when it pins the plugin (B-0087).
