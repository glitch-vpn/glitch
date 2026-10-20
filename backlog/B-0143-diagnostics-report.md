# B-0143: The diagnostics report

Domain: vpn, data
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0064
Milestone: B-0074 (M8)
Depends on: B-0089, B-0093, B-0064
Size: M

## What happens

There is no report to hand over.

## What should happen

One JSON: the versions, the OS, the routing mode, the provider; per server its results; the run's Debug
log. No key, UUID, password, subscription address, HWID or other provider. The security reviewer reads
it against a real core log before it ships.
