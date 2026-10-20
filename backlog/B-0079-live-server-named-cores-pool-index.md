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
