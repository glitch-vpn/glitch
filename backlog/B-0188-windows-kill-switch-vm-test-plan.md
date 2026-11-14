# B-0188: The Windows kill switch is walked on a VM

Domain: platform, vpn
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0179
Milestone: B-0077 (M12)
Depends on: B-0187
Size: M

## What happens

Nothing has proved that the kill switch holds.

## What should happen

A test plan on a Windows VM, written as AF-05 in `docs/qa/agent-flows.md` and walked: the switch on, the
engine dying, the service stopping, sleep and resume, and a network change, each proving with a capture
that nothing leaves outside the tunnel.
