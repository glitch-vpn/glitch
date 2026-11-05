# B-0352: The geo card shows «downloading 0 B» while a background download runs

Domain: app-ui, data
Kind: defect
Weight: cosmetic
Found: 2026-11-05, the re-review of B-0324
Related: B-0324

## What happens

Jobs on one geo address run one at a time in `GeoPipeline`. A manual refresh tapped while a background
download of the same address runs waits behind it, and the card shows «downloading 0 B» for as long as that
transfer takes (up to 30 minutes): the card sees only the progress of a download it started itself.

## What should happen

The card shows the progress of whatever download is running for the address.

## Notes

Needs a per-address progress channel on `GeoPipeline` that `GeoSettingsController` subscribes to.
