# B-0330: xray's own DNS lookups use the first proxy, not the balancer's pick

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-29, building B-0310 (core branch `fix/xray-ip-rules-on-names`)
Related: B-0310
Milestone: B-0068 (M2)
Lands in: libglitchcore, then the plugin, then this app

## What happens

With several servers and no direct outbound, the lookups xray makes for its own routing (IPOnDemand, and
IPIfNonMatch since B-0310) leave through the default outbound, `proxy-0`, not the balancer. With
`proxy-0` down, every name no domain rule matches stalls about 4 s and then fails, while the balancer has
live servers.

## What should happen

xray's internal DNS (`dns-internal`) follows the balancer, after the tiers, so a dead first server never
stalls resolution; a test with `proxy-0` dead and another server alive.

## Done

Released in core v0.2.10, plugin v0.2.10; the app reads the links (feat/B-0317-links merged) and pins it. The unencrypted mark is B-0336.
