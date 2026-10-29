# B-0331: On the desktop bridge a `process:` direct app is dialled before its tier's block

Domain: vpn, platform
Kind: defect
Weight: gets in the way
Found: 2026-10-29, the core-safety review of B-0326 (core branch `feat/specific-rule-is-exception`)
Related: B-0216, B-0326
Milestone: B-0068 (M2)
Lands in: libglitchcore, then the plugin, then this app

## What happens

On the desktop TUN bridge the per-process split is decided in the tun2socks dialer before the engine sees
the flow, so an app a tier sends `direct` by `process:` is dialled direct even to a site a block in the
same tier, or an earlier one, names.

## What should happen

A `process:` direct app still meets the blocks the tier order puts before it, on both engines, with a test
on the bridge.
