# B-0213: The phone's top bar is 76 high, where K1 draws 56

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-10-21, B-0105's builder
Related: B-0105
Milestone: B-0069 (M3)
Size: S

## What happens

`GlitchTopBar.mobileHeight` is 76; K1's phone top bar is 56. With F1's 32 icon buttons it reads sparse.

## What should happen

The phone's top bar is K1's.

## Done

c3453b2: The phone's top bar is 56 (K1). Read by the coordinator against the card and its tests (no separate review: no high-risk area).
