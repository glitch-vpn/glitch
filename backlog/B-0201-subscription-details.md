# B-0201: A subscription's details, when it is added and from the provider's menu

Domain: app-ui, data, copy
Kind: idea
Weight: blocks a release
Found: 2026-10-21, the person, on what a user sees of the addresses a provider names
Related: B-0200, B-0202, B-0112, B-0133, B-0043
Milestone: B-0070 (M4)
Depends on: B-0200, B-0202, B-0069
Size: M

## What happens

A user cannot see which addresses a subscription makes the app dial, nor set anything for one
provider alone.

## What should happen

The details B-0200 draws: in the add stepper after the check (B-0112), and from «Details» in the
provider's menu. The subscription's address masked until revealed, the routing address the last
response named, the profile's geo addresses and resolvers, and the provider's own TLS fingerprint,
which overrides the one in Settings (B-0133). Its strings go with flow A's copy (B-0110).
