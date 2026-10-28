# B-0216: A per-app «proxy» rule sits at a different place in the rule order on each engine

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-21, core lane C
Related: B-0097, B-0177
Milestone: B-0068 (M2)
Size: S
Lands in: libglitchcore

## What happens

mihomo prepends its IN-NAME rule ahead of the tiers and ahead of the kill-switches
(`internal/mihomoconfig/mihomoconfig.go:183`); xray puts its force-proxy rule after the tiers and the LAN
rule (`internal/xrayconfig/routing.go`, near the end of `applyRouting`). Neither matches the order
documented at `internal/routing/routing.go:59`, so a per-app proxy rule beats a block tier on one engine
and not on the other.

## What should happen

Both engines place it where `routing.go` documents, after the kill-switches; a smoke test holds it on
both.

## Decided, 2026-10-28

The person: a per-app «always through the VPN» flow beats direct, not block — every tier's block still
applies to it, and every non-block outcome becomes proxy for it. Normal flows keep the tier order.

The person, same day: when the profile sends local networks direct, that applies to a per-app VPN flow
too — after every tier's block, before the proxy.

## Done

Released in core v0.2.7, plugin v0.2.7; the app pins it.
