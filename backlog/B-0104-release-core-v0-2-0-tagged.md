# B-0104: Release core v0.2.0 and a tagged plugin

Domain: vpn, release
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0068 (M2)
Depends on: every other card of B-0068
Size: S
Lands in: libglitchcore, glitch_vpn_core_plugin, then a new ref here

## What happens

The plugin has no version of its own (`0.0.1`, pinned by commit); the core's README claims VMess; the
plugin's Getting-Started pins `v0.1.1`.

## What should happen

A core tag `v0.2.0` and a plugin tag carrying every card of B-0068, with the plugin's
`libglitchcore_version` and sha; both pages corrected; the plugin tagged at every core bump from then
on.

## Gate, 2026-10-21

Before the core is tagged: build the natives (`make build`) and walk TUN mode on the phone with the
plugin's example app (xray, mihomo, awg: connect, traffic, DNS, IPv6, disconnect), because the core's TUN
path moved to in-process bridges (the local-listener fix) and has only unit and proxy-mode smoke tests.
Windows TUN needs the person's elevation.
