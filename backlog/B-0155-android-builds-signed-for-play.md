# B-0155: Android builds are signed for Play

Domain: release
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0076 (M10)
Depends on: nothing
Size: S

## What happens

No upload key is set up.

## What should happen

The upload key lives in GitHub Secrets, with Play App Signing. The person creates the key.
