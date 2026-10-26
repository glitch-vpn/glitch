# B-0249: A user keeps any number of rule groups of their own, and a routing link adds one by name

Domain: data, vpn, app-ui, copy, design
Kind: decision
Weight: blocks a release
Found: 2026-10-26, the person, reviewing AS9/AP8/AM11 (the routing-link merge drawer)
Related: B-0022, B-0198, B-0126, B-0114
Milestone: B-0070 (M4)

## What happens

A `routing/add` link is merged into the user's one own group through a table of conflicts the user
resolves row by row (`lib/data/sources/routing_merge_plan.dart`, the drawer AS9/AP8/AM11). The person
finds it hard to use: URLs shown cut off cannot be told apart, and resolving conflicts is a chore.

## What should happen

Decided by the person on 2026-10-26: no merge and no conflict resolution. A user has any number of rule
groups of their own, beside the providers' groups; each behaves as a provider's group does — it is
switched on or off and has its place in the order, and where two groups' rules overlap the higher one
wins. A routing link opens a drawer (sheet on the phone) that only asks for the new group's name, then
adds the link's rules, geo addresses, resolvers and domain strategy as that group, held to the same
address rules a link is held to today. The merge plan and its drawer are deleted in the same change;
B-0198's frames are replaced by the naming frames. Advanced routing (B-0126) lists every group in order.

## Notes

What a group's resolvers and domain strategy mean when several groups carry them is the same question
the providers' groups already answer (the highest included group that sets one wins); the card that
builds this states it in `docs/map/data.md` and `vpn.md`.
