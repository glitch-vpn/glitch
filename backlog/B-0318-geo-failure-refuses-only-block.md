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

## Corrected, 2026-10-29

The domain review showed a user's `proxy` rule left out can send its traffic past a later `direct` tier
or to the direct catch-all in direct-all, outside the tunnel. So a user's `block` or `proxy` rule whose
file is missing refuses the connect; only a user's `direct` rule is left out and marked.

## Done

fd479c71 on oss. The marks are drawn by B-0021.
