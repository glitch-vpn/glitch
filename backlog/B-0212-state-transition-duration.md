# B-0212: Interactive states change in 140 ms, where F1 gives 200

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-10-21, B-0105's builder
Related: B-0105, B-0107
Milestone: B-0069 (M3)
Size: S

## What happens

`GlitchSurface.stateDuration` is 140 ms, and `docs/code-style.md` §1.5 names it; F1 gives its
transitions 200 ms.

## What should happen

The one state duration is the pages' (F1, F14); the constant and §1.5 follow, and every surface with it.
