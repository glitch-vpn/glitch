# B-0184: The app reads `vmess://` links

Domain: data
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0173, B-0185
Milestone: B-0067 (M1)
Depends on: B-0173, B-0087
Size: S

## What happens

The link parser refuses `vmess://`, as `subscription.md` says today.

## What should happen

The link parser reads `vmess://` in the forms the core takes, with fixtures made up or redacted, and a
subscription carrying VMess imports it.
