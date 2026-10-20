# B-0088: The core drops its legacy rule keys, and a comma cannot break a mihomo rule line

Domain: vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0013
Milestone: B-0068 (M2)
Depends on: B-0013
Size: S
Lands in: libglitchcore, then a new ref here

## What happens

Besides `routingTiers`, the core still reads the CSV keys `proxyRules`, `directRules`, `blockRules` and
`bypassCountries`. A comma inside a mihomo `DOMAIN`, `DOMAIN-SUFFIX` or `DOMAIN-KEYWORD` value breaks
its rule line.

## What should happen

The CSV keys go (delete rather than deprecate), and the core refuses such a comma.
