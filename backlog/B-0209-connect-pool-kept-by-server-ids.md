# B-0209: The live server is looked up in a pool rebuilt from today's rows, not the one the connect passed

Domain: data, vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-21, the review of B-0079, `lib/data/repositories/active_connection.dart:131`
Related: B-0079, B-0202, B-0025, B-0210
Milestone: B-0067 (M1)
Size: M

## What happens

B-0079 names the live server by the core's index into `connectPoolFor`, rebuilt from the stored rows
in their stored order. When that order changes under a live tunnel, the index lands on another row,
and where two links share an endpoint the endpoint check cannot tell: the wrong server is named.

## What should happen

The connect records the ids of the rows it handed the core, beside the selection, and the core's index
resolves to an id; the endpoint check stays as a sanity check. The column lands in the v10 that B-0025's
38l and B-0202 already move.

## How to see it

The reviewer's probe reproduced three paths, each failing on B-0079's tip:
- Undo of a delete within its countdown, after connecting the balancer: `restoreServer`
  (`config_repository.dart:308-320`) puts the row back inside the live pool; the core picks B, the app
  names X.
- A refresh at relaunch over a live tunnel, before the core's replay: `carries` is false for every
  row, so `_replaceServers` (`config_repository.dart:241-258`) deletes the live link if the provider
  dropped it; the core is on X, the app names B.
- A refresh after the replay where the core spells a host differently (B-0210): that row is not
  protected, and its deletion shifts every later position.

## Notes

The record keeps the third path's row from deletion, and the connect's ids put every later position
right. It does not name that row: the endpoint check still reads the core's spelling against the saved
host, so a host the core spells differently shows under the core's own name until B-0210 reads hosts as
the core spells them. `active_connection_test.dart` holds the path to that behaviour.

## Done

2e755b7: the live server resolves the core's index to a recorded id; a record with no tunnel behind it after the replay is dropped. A host the core spells differently still shows under the core's name until B-0210. Two reviews (domain, security) found the stale record; fixed before the merge. Not yet walked live on the phone.
