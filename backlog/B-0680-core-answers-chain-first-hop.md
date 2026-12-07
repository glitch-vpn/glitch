# B-0680: The core says whether a link can open a chain, not only whether it can follow in one

Domain: vpn
Kind: debt
Weight: cosmetic
Found: 2026-12-07, the reviews of B-0669's app step (Claude and Grok), `lib/data/vpn/route_targets.dart`
Related: B-0669

## What happens
The core's link check answers `carried` (the link runs in a pool) and `laterHop` (it can follow another hop in a named
chain). On xray every hop of a chain, the first included, must be one xray can chain (VLESS, VMess, Shadowsocks,
Trojan; `internal/xrayconfig/targets.go` `chainableOnXray`), which `carried` does not say. The app therefore reads a
chain's first hop on xray as `carried && laterHop` (B-0669's decision), which is stricter than the core: `laterHop` also
holds checks that apply only after the first hop (an ECH lookup, a transport mask, a browser dialer), so such a link
cannot open a chain on xray in the app although the core would build it.

## What should happen
The verdict also answers whether the link can open a chain on that engine, from the same path a chain start takes, and
the app reads that for a first hop.

## How to see it
A named chain whose first hop is a VLESS link with an ECH lookup, followed by a second VLESS hop: the rule shows as not
applying on xray.

## Notes
A core field, a plugin bump and a one-line change in the app; no app-side list of protocols.
