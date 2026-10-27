# B-0198: The pages draw the drawer that merges a routing link into the user's rules

Domain: design
Kind: idea
Weight: blocks a release
Found: 2026-10-21, the person's answer on B-0022
Related: B-0022, B-0114
Milestone: B-0070 (M4)
Depends on: nothing
Size: S

## What happens

No frame shows what a `glitchvpn://routing/add/` link adds before it is stored.

## What should happen

The pages draw a drawer in each shell, and its sheet on the phone, holding a table of the link's rules,
geo addresses, resolvers and domain strategy against the user's own group: a new row, a row already there, and a conflict whose
choice starts on the link's side and can be switched to the user's, row by row; then accept and cancel.
It goes to the design through the coordinator (`docs/map/design.md`).

## Withdrawn, 2026-10-26

The person dropped the merge: a routing link adds a group of its own by name (B-0249). The pages draw the naming drawer instead of this one.

## Done

Withdrawn on 2026-10-26: no merge drawer; a routing link becomes a group of the user's own (B-0249), drawn as the naming drawer with its rule list (B-0114).
