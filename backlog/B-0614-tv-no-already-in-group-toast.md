# B-0614: The TV says nothing when an added server is already in the group

Domain: app-ui, copy
Kind: defect
Weight: cosmetic
Found: 2026-12-01, the qa walk of B-0608
Related: B-0469, B-0609

## What happens

Adding a server that is already in the group shows «Уже в группе» in a toast on Windows; on the TV the
add ends with no toast at all. Not checked against the design.

## What should happen

The TV tells the outcome of an add as the other shells do, or the design says why it does not.

## How to see it

On the stick, add a single link already in My servers through Type a link (TV20).
