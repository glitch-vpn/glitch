# B-0097: The exit-address echo bypasses the routing rules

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

The echo to `api.ipify.org` and `api6.ipify.org` rides the user's and the provider's tiers, so a profile
that rejects ipify blocks it and K22 reads «Could not be checked».

## What should happen

The echo dials through an inbound of its own pinned to the proxy outbound, outside the tiers.

## Notes

Decided by the person on 2026-10-20 (D-6): the echo host stays `api.ipify.org`; this card is the fix.

## Done

libglitchcore main 8fe8537 (2026-10-21): the echo has its own rule-only xray inbound ahead of the tiers, and mihomo pins it to the proxy or balancer; measured with a tier sending the echo's address direct.
