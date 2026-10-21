# B-0091: Log lines and connection events carry the core's time, level and component

Domain: vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0068 (M2)
Depends on: nothing
Size: S
Lands in: glitch_vpn_core_plugin, then a new ref here

## What happens

The plugin keeps a log line as `{message, at}` stamped by its own clock and drops a line identical to
the last; a connection event's `at` is the plugin's parse time.

## What should happen

`VpnLog{at, level, component, message}` is parsed from the core's JSON with the core's `ts`, with no
dedupe; `VpnConnEvent.at` is the core's `ts`.

## Done

In `glitch_vpn_core_plugin` main, 2026-10-21 (d438d5a to 7310b8f, lane P1); the app follows when it pins the plugin (B-0087).
