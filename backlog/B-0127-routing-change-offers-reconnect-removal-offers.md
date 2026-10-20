# B-0127: A routing change offers Reconnect, and a removal offers Undo

Domain: app-ui, copy
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0072 (M6)
Depends on: B-0054, B-0124
Size: S

## What happens

A routing change gives no sign that it waits for the next connection.

## What should happen

K16's two toasts: «Applies on next connection» with Reconnect, and Undo after a removal.
