# B-0173: The core connects VMess links

Domain: vpn
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0184, B-0185
Milestone: B-0068 (M2)
Depends on: nothing
Size: S
Lands in: libglitchcore, then a new ref here

## What happens

The core has no VMess parser, though xray and mihomo carry it upstream.

## What should happen

A VMess parser in `xrayconfig` and `mihomoconfig`, and a pinger path.

## Notes

Decided by the person on 2026-10-20: VMess is in v1. It is cheap.

## Done

core main 24aa62e: VMess (v2rayN JSON and the URI form) on xray and mihomo through one parser, `internal/vmesslink`; smoke-tested over TCP and WebSocket on both engines. A malformed link errors as «<protocol>: malformed link» (`internal/sharelink`). The app reads the links with B-0184/B-0191/B-0193 after the pin.
