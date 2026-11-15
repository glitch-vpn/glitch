# B-0463: The Routing Inspector shows a direct app's flow the core refused

Domain: vpn, app-ui
Kind: idea
Weight: gets in the way
Found: 2026-11-15, the independent review of B-0462
Related: B-0462

## What happens

Since B-0462 the core refuses a direct app's flow at the bridge when its name or an address is blocked or
cannot be resolved. The log names no destination (by design), and the refused flow never reaches mihomo,
so it has no connection event: nothing tells the user which address their direct app was refused for.

## What should happen

A refusal at the bridge raises a connection event (the inspector's opt-in channel, where destinations
belong) with the destination, the app and the reason, shown as a reject in the Routing Inspector; never in
the log.

## Notes

`internal/core/engine_mihomo_bridge_proxy.go`'s refusal sentinels; the inspector's event shape in the
plugin (add-only payload fields).
