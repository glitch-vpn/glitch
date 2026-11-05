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

## Card
Goal: On the desktop bridge a `process:` direct app meets every block its tier, or an earlier tier, names, on both engines.
Out of scope: Android's `app:` rules; group order (B-0341); anything in this app beyond the pin bump.
Domains: vpn (libglitchcore, and the tun2socks fork if the per-process dial is decided there)
Contract: none — the app passes the same config; only the core's dial decision changes
Design: none
Copy: none
Flows: none (the coordinator walks a process rule on Windows after the pin bump)
Done when: the core's own gate passes (its Makefile / CI commands); a bridge test shows a `process:` direct app to a blocked site is refused and to an unblocked one dialled direct, on xray and on mihomo
Base: libglitchcore main at ae2b4cb
