# B-0310: Under IPIfNonMatch, xray never applies a geoip or CIDR rule to a name

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-28, the independent review of core `fix/m2-routing-edges` (3083888), measured
Related: B-0309
Milestone: B-0068 (M2)
Lands in: libglitchcore, then the plugin, then this app

## What happens

xray resolves a name for IPIfNonMatch only when its first pass finds no rule (`router.go:219`), but the
core's routing ends with a catch-all rule per inbound (`tun2socks`, `forceproxy`), which always matches
on the first pass. So a `geoip:` or CIDR entry, a block included, never applies to a flow addressed by
name: a tier `block: geoip:cn` and a name resolving into it give the catch-all under IPIfNonMatch and
`block` under IPOnDemand. IPIfNonMatch behaves as AsIs, which is not why a provider asks for it
(`docs/map/vpn.md`, *DNS, by engine*).

## What should happen

Under IPIfNonMatch an IP rule applies to a name whose first pass matches nothing but the catch-all, on
both normal and per-app flows, with a test through xray's real router.

## Done

Released in core v0.2.8, plugin v0.2.8; the app pins it.
