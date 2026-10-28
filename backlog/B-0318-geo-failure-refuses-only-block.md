# B-0318: A geo file that fails to build refuses the connection whatever the rule's outcome

Domain: vpn, data
Kind: decision
Weight: cosmetic
Found: 2026-10-28, the person's review of how strict the rules are against other clients
Milestone: B-0068 (M2)

## What happens

A user's geo rule whose file does not build refuses the connect (`docs/map/vpn.md`), even for a `direct` or `proxy` rule whose loss only sends traffic through the tunnel.

## What should happen

Only a `block` rule's missing geo file refuses the connect; a `direct` or `proxy` rule without its file is left out and marked.
