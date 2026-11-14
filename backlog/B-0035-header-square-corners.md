# B-0035: The desktop header's top corners are square where the design rounds them

Domain: platform, app-ui
Kind: debt
Weight: cosmetic
Found: 2026-09-04, the shell work, from its list of debts
Related: B-0009
Milestone: B-0075 (M11)
Size: S

## What happens

The design rounds the desktop header's top corners, and B-0009's frameless window draws them square.
Rounding them needs a transparent window, which changes how the system composites the whole app.

## What should happen

Someone decides it is worth a transparent window; until then the corners stay square.
