# B-0269: A ping ignores a pinned engine

Domain: vpn, data
Kind: defect
Weight: cosmetic
Found: 2026-10-26, the security review of the core's B-0225 fix
Related: B-0225, B-0059
Milestone: B-0068 (M2)
Lands in: libglitchcore, then glitch_vpn_core_plugin, then this app

## What happens

`measurePings` takes the links alone (`home_notifier.dart` pings every `rawLink`), and the core's pinger
picks the engine per link, falling back to mihomo for a link xray cannot carry. With xray pinned, such a
link pings as alive though a connect on the pinned engine refuses it. Security refusals never fall back
(fixed on the B-0225 branch), so this is a wrong number, not an exposure.

## What should happen

The ping request carries the pinned engine (a field in its JSON, not a new export), the pinger then
measures on that engine only, and the app passes it when one is pinned.

## Core side, 2026-10-28 (unreleased)

libglitchcore d99711c (local main, not pushed): `pinger.Request` takes an optional `"engine"`
(`"xray"`, `"mihomo"`, `"awg"`); with it every link is measured on that engine alone, a link it cannot
carry answers `alive:false` with `error:"link not carried by the pinned engine"`, and the mihomo retry
of an xray capability refusal is skipped. Left: the plugin passes the field, the app passes the pinned
engine when one is pinned.

## Done

Core v0.2.5 (d99711c), plugin v0.2.5 (ee19512), app a8fb8629: a ping with an engine pinned is measured
on that engine alone; auto passes none.
