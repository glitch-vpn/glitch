# B-0231: A process rule reads as supported on mihomo on Android

Domain: data, vpn
Kind: defect
Weight: cosmetic
Found: 2026-10-21, the conformance suites of routing.md and geo.md
Related: B-0081, B-0082
Milestone: B-0067 (M1)
Size: S

## What happens

`_supported` marks `process:` as supported on mihomo on Android; routing.md says Android has no
equivalent.

## What should happen

`process:` on Android is marked unsupported on every engine, as the page says.

## Done

797ff1d: `process:` is supported on desktop only across all engines; the skipped `routing.md` conformance test now runs and passes.
