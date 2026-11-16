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

2026-11-16, the person: the Play developer account that held `app.glitch.vpn` sat on a Google Workspace
that was cancelled, and Google refused to restore it, so the old listing is out of reach for good. The
open app therefore goes to a new developer account under a new package id, because Play never frees a
package name. Nothing is lost by that: the old installs could not take an update under a new key from
either channel, and the two apps can stand side by side. The proposal is one app-signing key that signs
the GitHub APKs and is uploaded to the new Play app as its signing key, so the two channels update each
other, with a separate upload key. Open: the package id, and where the person keeps the key's backup.
