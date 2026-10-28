# B-0305: The engine mirror does not know mihomo's certificate checks

Domain: vpn
Kind: defect
Weight: cosmetic
Found: 2026-10-28, the app's engine mirror for the core's REALITY rules
Related: B-0271, B-0303
Milestone: B-0068 (M2)

## What happens

mihomo's `applyCertChecks` refuses a link with more than one `pcs` or `hpkp` pin, more than one `vcn`
name, or an invalid `ech`; `mihomoCarries` (`engine_support.dart`) does not know it, so the app can send
such a link to mihomo, which then fails the whole start.

## What should happen

The mirror refuses what `applyCertChecks` refuses, so such a link goes to xray when xray carries it or is
left out of the pool, with tests per case.

## Done

The mirror refuses what `applyCertChecks` refuses (71d373e6).
