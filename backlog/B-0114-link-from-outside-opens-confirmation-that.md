# B-0114: A link from outside opens a confirmation that shows what it adds

Domain: app-ui, data, copy
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0022
Milestone: B-0070 (M4)
Depends on: B-0022, B-0150, B-0112
Size: M

## What happens

Nothing shows a link that arrives from outside the app.

## What should happen

A sheet stores nothing until the user accepts and shows the decoded target (the host, the profile),
never the raw link; then the stepper. The pages do not draw it yet: it goes to the design through the
coordinator first.
