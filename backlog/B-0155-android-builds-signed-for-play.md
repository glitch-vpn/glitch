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

## Decided, 2026-11-16

The person: the open app is signed with a new key, not the proprietary app's. The repository's
`KEYSTORE_*` secrets still hold the old key, and `release.yml` signs a final tag with them; that changes
with this card, before any final tag is cut. Open for this card:
- the package id (`app.glitch.vpn` under a new key cannot update the old installs, and on Play it needs
  the old listing's upload-key reset or a new listing);
- where the new key's backup lives (the person's).
