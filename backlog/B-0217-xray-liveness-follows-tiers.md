# B-0217: xray's liveness probe follows the routing tiers, so a rule can make a working link read as down

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-21, core lane C
Related: B-0097
Milestone: B-0068 (M2)
Size: S
Lands in: libglitchcore

## What happens

xray's liveness goes through the authenticated tun2socks inbound and follows the tiers, so a profile
that rejects the probe host reads as link-down; the echo runs only after link-up, so it is suppressed
too.

## What should happen

Liveness, like the echo, is pinned to the proxy whatever the tiers say.

## Done

Released in core v0.2.7, plugin v0.2.7; the app pins it.
