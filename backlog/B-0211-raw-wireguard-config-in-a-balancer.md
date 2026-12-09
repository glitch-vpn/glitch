# B-0211: A raw WireGuard config in a balanced group makes the whole pool one link to the core

Domain: vpn, data
Kind: defect
Weight: gets in the way
Found: 2026-10-21, the review of B-0079, read in `libglitchcore` `internal/core/netutil.go:42-46` (not run)
Related: B-0079, B-0209
Milestone: B-0068 (M2)
Size: S
Lands in: libglitchcore, then glitch_vpn_core_plugin (new ref)

## What happens

`splitEngineLinks` treats the whole config as one link whenever it contains `[Interface]`. A balancer
over the «My own» group holding a pasted raw WireGuard config and anything else reaches mihomo or awg as
one link, and the app's positions no longer line up with the core's.

## What should happen

The core splits a pool that mixes a raw config with links, or the app hands a raw config to the core
only alone. Decide in the core repository; confirm by running it, since this was read, not run.

## Evidence

2026-10-21, core lane D: the core now refuses a pool mixing a raw `[Interface]` config with links. The app never pools a raw config with anything: it encodes each as `awg://` plus the base64url of the INI with an optional `#name` (the core's `awgconfig.EncodeLink` format). A raw config alone still connects.

## Done

core main 912f3fc: The core refuses a pool mixing a raw `[Interface]` config with links or a second config (headers read as the INI parsers read them); a raw config alone still connects. The app pools `awg://` links (Evidence). Reviewed (style and core safety in one pass), findings fixed before the push.
