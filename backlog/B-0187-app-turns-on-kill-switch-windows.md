# B-0187: The user turns on the kill switch on Windows

Domain: platform, app-ui, vpn, copy
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0188, B-0697
Milestone: B-0075 (M11)
Depends on: B-0179, B-0186, B-0123
Size: M

## What happens

Nothing in the app turns a kill switch on.

## What should happen

The row B-0186 draws, stored and passed to the core on connect; the state it draws while traffic is
held. Walked live, since goldens cannot see it.

The walk runs in the Windows virtual machine of B-0697, never on the host.
