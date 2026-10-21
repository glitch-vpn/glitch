# B-0079: The live server is named by the core's pool index, not its endpoint

Domain: vpn, data
Kind: defect
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0067 (M1)
Depends on: nothing
Size: M

## What happens

The app joins the core's active-connection event to the stored rows on host, port and protocol
(`active_connection.dart`) and never reads its `index`, so two links on one endpoint are confused.

## What should happen

The live server is the row at the event's `index` in the pool the connect passed, and that order
survives the app's process dying, so a reattach names the same row.

## Card
Goal: The live server is the row at the index the core reports, in the pool the connect passed, and a
reattach after the app's process died names the same row.
Out of scope: Any change to the core or the plugin: if the event lacks what is needed, stop and say so.
How the live server is drawn (M5).
Domains: data (`lib/data/repositories/active_connection.dart`, and where the connect builds the pool);
vpn (only reading the event's `index` from the pinned plugin).
Contract: none.
Design: none.
Copy: none.
Flows: UC-06.
Done when: a test with two stored links on one endpoint names the one the core reports; a test of a
reattach with the pool order rebuilt from storage names the same row; `flutter test test/data` green;
`flutter analyze` clean.
Base: oss at the commit that added this section.

## Done

bbadb7f, dc5ee4c, 5ce8e8e. The live server is the row at the core's index in `connectPoolFor`, the one
list the connect hands the core; a link whose host has capitals now matches its own row. The pool is
rebuilt from the stored order rather than recorded at connect, so a reorder under a live tunnel can
still misname one of two links on an endpoint: B-0209, with B-0210 and B-0211 found beside it.

## Cost

fullstack (Opus, medium): 170k tokens, 98 tool calls, 18 min over two rounds. domain-reviewer (Opus,
xhigh): 194k tokens, 74 calls, 14 min, no blocking finding, one that became B-0209.
