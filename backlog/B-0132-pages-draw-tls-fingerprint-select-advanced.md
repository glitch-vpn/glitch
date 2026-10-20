# B-0132: The pages draw a TLS fingerprint select in Advanced › Connection

Domain: design
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0133
Milestone: B-0072 (M6)
Depends on: nothing
Size: S

## What happens

K14-K19 have no fingerprint control.

## What should happen

One select in Advanced › Connection: «From the server» by default, then the engine's list
(`fingerprintsFor(engine)`). Drawn on the pages first; it goes to the design through the coordinator
(`docs/map/design.md`).
