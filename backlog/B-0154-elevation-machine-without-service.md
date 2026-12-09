# B-0154: Elevation on a machine without the service

Domain: platform
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none, B-0697
Milestone: B-0075 (M11)
Depends on: nothing
Size: S

## What happens

Nothing has walked UC-03 or the `ensureAdmin` paths on the open client.

## What should happen

UC-03 walked on a machine with no service, each path of `ensureAdmin` seen.

The walk runs in the Windows virtual machine of B-0697, never on the host.
