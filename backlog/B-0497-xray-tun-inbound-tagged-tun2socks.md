# B-0497: xray's TUN inbound is still tagged `tun2socks`

Domain: vpn
Kind: debt
Weight: cosmetic
Found: 2026-11-17, the elevated Windows walk of B-0246 (core v0.2.23)
Related: B-0246, B-0496

## What happens
In the main variant xray is fed by sing-tun, yet every proxied row in the Routing Inspector shows the
inbound tag `tun2socks`, a name left from the bridge, which that variant no longer links.

## What should happen
The inbound is named for what it is in each variant, and the Inspector shows that name.

## How to see it
Windows, elevated, xray engine: connect, open the Routing Inspector, read the Inbound column.

## Notes
Only the name; routing is unaffected. The `forcedirect` and `forceproxy` inbounds are named for what
they do and stay. Lands with the next core release (B-0496 is one).

## Done, 2026-11-17

Core v0.2.25: the main variant's TUN inbound is `tun`, the tun2socks variant's stays `tun2socks`, proxy
mode's inbound is `socks`; the routing and DNS rules match both tags. The app reads no tag by value.
Released with B-0496; seen on Windows in its elevated walk.
