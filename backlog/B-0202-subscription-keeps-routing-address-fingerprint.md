# B-0202: A subscription keeps the routing address it named last, and its own fingerprint

Domain: data, vpn
Kind: idea
Weight: blocks a release
Found: 2026-10-21, the person, on what a user sees of the addresses a provider names
Related: B-0201, B-0133, B-0025, B-0199, B-0208
Milestone: B-0067 (M1)
Depends on: nothing
Size: S

## What happens

An `autorouting` address is re-read from every response and kept nowhere, so nothing can show it; a
TLS fingerprint can only be one for every provider.

## What should happen

The provider's row keeps the routing address the last response named, for showing only: the refresh
still reads it from each response and never dials a kept one. The row also keeps the provider's own
fingerprint, null meaning the one in Settings; connect passes the provider's when it has one. Both
columns land in the same v10 as B-0025's 38l, so the schema moves once. `routing.md`'s «Nothing
stored» is reworded with B-0199: stored to be shown, never to be fetched from.
