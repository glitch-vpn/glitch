# B-0133: A user chooses the TLS fingerprint

Domain: app-ui, vpn, data
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0072 (M6)
Depends on: B-0132, B-0123
Size: S

## What happens

The plugin's `connect(fingerprint:)` and the core's `ApplyFingerprint` exist; the app passes none.

## What should happen

The select B-0132 draws, stored: «From the server» passes nothing, any other choice is validated against
`fingerprintsFor(engine)` at connect. A provider's own choice in its details (B-0201, B-0202) overrides
it for that provider's servers.

## Notes

Decided by the person on 2026-10-20 (D-7): it is in v1.
