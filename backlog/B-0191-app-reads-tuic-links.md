# B-0191: The app reads `tuic://` links

Domain: data
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0174, B-0192
Milestone: B-0067 (M1)
Depends on: B-0174, B-0087
Size: S

## What happens

The link parser refuses `tuic://`, as `subscription.md` says today.

## What should happen

The link parser reads `tuic://` in the forms the core takes, with fixtures made up or redacted, and a
subscription carrying TUIC imports it.
