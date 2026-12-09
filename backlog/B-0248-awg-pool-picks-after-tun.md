# B-0248: A pool of several AmneziaWG links gets a made-up tunnel address

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-21, B-0229; the cause read on 2026-10-26 (plugin 7ad5f67, core 7396008)
Related: B-0229
Milestone: B-0068 (M2)
Lands in: libglitchcore, then glitch_vpn_core_plugin, then this app

## What happens

For a pool of several `awg://` links the plugin builds the TUN before the core picks a link:
`connect` reads `[Interface]` addresses through `debugWgInterface(config)` (`lib/glitch_vpn_core.dart`
~:1442), finds none for a pool and falls back to 10.0.0.2/32 (`_tunAddressV4`, :890), then
`prepareTunnel` builds the TUN with it. The core's `Start` runs `pickAwgConfig` (a ping probe, then the
strategy) only afterwards (`internal/core/awg.go`), so the chosen link's own addresses and its IPv6 never
reach the TUN.

## What should happen

The core exposes the pick as a call the plugin makes first: it takes the links and the opts, runs
`pickAwgConfig` once, and returns the chosen link and its `[Interface]` v4/v6 addresses and whether its
peers carry IPv6; the plugin builds the TUN from them and hands the chosen link to `Start`, which then
does not pick again. A new core entry or opts key, mirrored in the plugin (the core's CLAUDE.md rule on
exports applies).

## Done

Core v0.2.2 (19c5da9) exports `AwgPick`: the start request in, `{index, addresses, peersCarryV6}` out
(the link, with its key, stays in the core); addresses are only those a TUN can carry, and a link left
with none is refused. Start takes `awgPicked` and does not probe again. Plugin v0.2.2 (7153b49) holds a
TUN with the default addresses while the pick probes, so a reconnect never runs outside the tunnel,
then re-establishes it with the pick's addresses; a failure at either step tears the tunnel down, on
the Dart and the Kotlin side. Two security reviews; core smoke suite green. Not connected live with an
awg pool (no awg pool to hand).
