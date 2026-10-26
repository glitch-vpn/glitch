# B-0113: Closing a checked subscription asks first

Domain: app-ui
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0070 (M4)
Depends on: B-0112
Size: S

## What happens

Nothing asks before a checked subscription is thrown away.

## What should happen

F13 «Close without adding?» (AS7, AM7).

## Done

7414ff5: F13 «Close without adding?» over a recognised subscription link (steps 2.2 and 2.3), on the close control and on the system back.
