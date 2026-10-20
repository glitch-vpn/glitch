# B-0176: AmneziaWG 3.x configs connect

Domain: vpn, data
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0068 (M2)
Depends on: nothing
Size: M
Lands in: libglitchcore, glitch-vpn/docs, then a new ref here

## What happens

The core vendors amneziawg-go `v0.2.15`, which does not read AWG 3.x configs.

## What should happen

The core takes AWG 3.x, core first: amneziawg-go bumped past `v0.2.15`, or a backport onto 2.x, with the
new keys read. The app's `.conf` reader takes the new keys after the ref bump, and `subscription.md`
names them.

## Notes

Decided by the person on 2026-10-20: AWG 3.x is in v1. The person believes a backport from 2 exists;
check upstream before sizing.

## Evidence

2026-10-20: the core pins `github.com/amnezia-vpn/amneziawg-go v0.2.15`; upstream tags `v3.1.20260828`.
