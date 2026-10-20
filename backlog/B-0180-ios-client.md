# B-0180: An iOS client — undecided

Domain: vpn, platform
Kind: decision
Weight: gets in the way
Found: 2026-10-20, the v1 implementation plan
Related: B-0189
Milestone: B-0078 (After v1)
Depends on: nothing
Size: L
Lands in: glitch_vpn_core_plugin, libglitchcore, then a new ref here

## What happens

The plugin's iOS folder is a stub; the core has a `tunFd` path but no Network Extension glue.

## What should happen

Undecided: the person has not said whether iOS is built. It is the market's most frequent ask, and
without it a provider cannot recommend one client for every device. Nothing in v1 assumes Android or
Windows in a shared layer.
