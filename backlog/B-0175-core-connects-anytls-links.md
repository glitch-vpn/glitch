# B-0175: The core connects AnyTLS links

Domain: vpn
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0193, B-0194
Milestone: B-0068 (M2)
Depends on: nothing
Size: S
Lands in: libglitchcore, then a new ref here

## What happens

mihomo `v1.19.27` carries AnyTLS (`adapter/outbound/anytls.go`), but `mihomoconfig` has no case for it;
xray-core `v1.260327.0` has no AnyTLS outbound, so AnyTLS runs on mihomo only.

## What should happen

An AnyTLS case in `mihomoconfig`, a pinger path, and engine selection that sends an AnyTLS group to
mihomo.

## Notes

Decided by the person on 2026-10-20: AnyTLS is in v1.

## Done

core main 76173b9: AnyTLS on mihomo; smoke-tested on mihomo's own loopback server. A malformed link errors as «<protocol>: malformed link» (`internal/sharelink`). The app reads the links with B-0184/B-0191/B-0193 after the pin.
