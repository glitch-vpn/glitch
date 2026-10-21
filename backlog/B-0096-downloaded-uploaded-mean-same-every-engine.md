# B-0096: Downloaded and uploaded mean the same on every engine

Domain: vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0068 (M2)
Depends on: nothing
Size: S
Lands in: libglitchcore, then a new ref here

## What happens

xray counts proxy outbounds only; mihomo counts direct traffic too.

## What should happen

Both report the tunnel's proxied traffic.

## Done

core main a7cd6bf: mihomo's rx and tx count only proxied traffic, from zero each session. Reviewed per commit by the core's own safety and style reviewers.
