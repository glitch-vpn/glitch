# B-0179: The core blocks traffic outside the tunnel on Windows

Domain: vpn, platform
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0186, B-0187, B-0188
Milestone: B-0068 (M2)
Depends on: nothing
Size: L
Lands in: libglitchcore, glitch_vpn_core_plugin, then a new ref here

## What happens

The core has no firewall or WFP code, so on Windows traffic leaves outside the tunnel whenever the
tunnel is down. On Android the system's lockdown does this (B-0152).

## What should happen

A WFP filter in the core, turned on by an `EngineStart` opts key, that lets out only the tunnel and the
server's own address while the switch is on, and keeps holding when the engine dies or the service
stops, until the user disconnects or turns it off.

## Notes

Decided by the person on 2026-10-20: the kill switch is in v1 on Windows too, and is tested properly
(B-0188).

## Decision, 2026-10-26

The person: q13 the person clicks UAC when asked.
