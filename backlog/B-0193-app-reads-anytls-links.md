# B-0193: The app reads `anytls://` links

Domain: data
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0175, B-0194
Milestone: B-0067 (M1)
Depends on: B-0175, B-0087
Size: S

## What happens

The link parser does not know `anytls://`.

## What should happen

The link parser reads `anytls://` in the forms the core takes, with fixtures made up or redacted, and a
subscription carrying AnyTLS imports it.
