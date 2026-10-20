# B-0177: The core routes a rule to a named server or group, and chains servers

Domain: vpn
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0181, B-0182, B-0183
Milestone: B-0068 (M2)
Depends on: B-0181
Size: L
Lands in: libglitchcore, glitch_vpn_core_plugin, then a new ref here

## What happens

Tiers carry block, direct and proxy only, with one proxy pool per session.

## What should happen

Tiers gain named outcomes (`proxy:<group>`), and the core builds one outbound or group per name; a chain
is xray's `dialerProxy` and mihomo's `dialer-proxy`. The plugin's routing types carry both, and its
example app shows them.
