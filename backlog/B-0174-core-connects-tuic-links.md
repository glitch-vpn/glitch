# B-0174: The core connects TUIC links

Domain: vpn
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0191, B-0192
Milestone: B-0068 (M2)
Depends on: nothing
Size: S
Lands in: libglitchcore, then a new ref here

## What happens

mihomo `v1.19.27` carries TUIC (`adapter/outbound/tuic.go`), but `mihomoconfig` has no case for it;
xray-core `v1.260327.0` has no TUIC outbound, so TUIC runs on mihomo only.

## What should happen

A TUIC case in `mihomoconfig`, a pinger path, and engine selection that sends a TUIC group to mihomo.

## Notes

Decided by the person on 2026-10-20: TUIC is in v1.
