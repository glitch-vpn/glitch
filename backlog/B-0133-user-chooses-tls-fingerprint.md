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

## Card
Goal: In Advanced, Connection has the TLS fingerprint select (K15, NP19, NM28); the choice overrides each server's own fingerprint at connect, «From the server» leaves it; under engine Auto only names both engines take are offered, a pinned engine shows its own list.
Out of scope: the subscription details' fingerprint (AM14 exists).
Domains: app-ui (Connection tab row and select/sheet), data (the stored choice: a settings column needs schema step v26), vpn (passing it in `vpn_service.dart` where the provider fingerprint is passed today, ~293).
Contract: the stored setting and where connect reads it.
Design: K15, NP19, NM28; the pages win.
Copy: merged (`settings.tlsFingerprint.*`).
Flows: from `dart run tool/areas.dart --files <changed>`.
Done when: drawn on each shell and the phone; a test that the chosen fingerprint reaches the core's links on each engine and «From the server» leaves them; migration validated to 26; analyze clean; areas' tests green.
Base: oss at c81ac506
