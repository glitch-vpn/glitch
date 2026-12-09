# B-0695: A transfer whose peer resets waits for its deadline

Domain: data
Kind: defect
Weight: gets in the way
Found: 2026-12-09, a review of the Linux socket-error fix (PR #1), probe `done_probe`
Related: B-0473

## What happens
On the device link, after a write fails because the peer reset the connection, `flush()` on the socket never
completes (still pending after 3 s in the probe). A reset during `send` or `receive` therefore ends only when the
transfer's deadline runs out, not at once: the person waits for the deadline on a phone or a TV that already knows the
other end is gone.

## What should happen
A reset or a broken pipe during a transfer ends it at once with the failure the wire already reports for a dropped
connection («Connection closed»), without waiting for the deadline.

## How to see it
The review's probe in the scratchpad (`review-link/probe/done_probe`): a listener that accepts and closes without
reading, a client that writes and then flushes; `flush()` stays pending.

## Notes
Not caused by the fix for the uncaught `socket.done` error; seen while reviewing it. The stream delivers the error or
onDone to `LinkWire`, so the wire knows; what waits is the code awaiting `flush()`.

## Done
Pull request #8, merged 2026-12-09: a flush on the device link keeps reading while it waits and ends with
«Connection closed» as soon as the peer closes; a peer that floods more than one frame meanwhile is closed too. Before,
both a phone's send and a TV's send waited 11.5 s of a 12 s deadline; after, under a second. Device-link tests 132
passed; CI green. Not walked between a phone and the stick yet.
