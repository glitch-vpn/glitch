# B-0245: A VLESS link that names its encryption runs without it

Domain: vpn, data
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the engine bump (B-0243); the core hard-codes VLESS `encryption: none`
Related: B-0243
Milestone: B-0068 (M2)
Lands in: libglitchcore, then glitch_vpn_core_plugin, then this app

## What happens

A `vless://` link carrying `encryption=mlkem768x25519plus…` (VLESS post-quantum encryption, Xray PR
5067) is built with `encryption: none`: the option is dropped without a word. A server that requires it
refuses the handshake, so the server shows as broken; with no TLS on top, the core's new #6303 rule
refuses the link on a public host anyway.

## What should happen

The core carries VLESS encryption as the link names it on xray (mihomo: check whether it reads it), or
refuses the link with its reason; the app keeps such a link off an engine that cannot carry it.

## Done

core 9ea31d4 (main, not yet tagged): a `vless://` link's `encryption=mlkem768x25519plus…` is checked by `internal/vlessencryption` against the form both engines run and carried into the outbound on xray and mihomo; it counts as secured for xray's no-TLS rule; any other value (e.g. `auto`) is refused instead of running unencrypted; the log scrubber redacts the value. Smoke: xray and mihomo clients complete the handshake against an encrypting xray server. The app needs nothing new to route it (both engines carry it); it reaches users with the next core tag.
