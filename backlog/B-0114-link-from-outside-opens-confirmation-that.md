# B-0114: A link from outside opens a confirmation that shows what it adds

Domain: app-ui, data, copy
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0022, B-0198
Milestone: B-0070 (M4)
Depends on: B-0022, B-0150, B-0112, B-0198
Size: M

## What happens

Nothing shows a link that arrives from outside the app.

## What should happen

A sheet stores nothing until the user accepts and shows the decoded target (the host, the profile),
never the raw link; then the stepper. A `routing/add` link opens a drawer instead: a table of the
profile's rules, geo addresses, resolvers and domain strategy against the user's own group, each conflict set to the link's side,
with a choice per row (B-0022). The pages do not draw either yet (B-0198).

2026-10-26, B-0150: a `glitchvpn://routing/add` link from outside lands in the add stepper and shows its unreadable message, as a paste of it does, until this drawer exists.
