# B-0183: An advanced rule routes to a named server or group, or through a chain

Domain: app-ui, vpn, data
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0181
Milestone: B-0072 (M6)
Depends on: B-0182, B-0177, B-0087, B-0126
Size: M

## What happens

The advanced rules table can only send a rule through the VPN, around it, or block it.

## What should happen

The outcome selector and rule row B-0182 draws, stored with the rule and passed to the core; a name that
no longer exists is marked on its row, as `routing.md` (B-0181) says.
