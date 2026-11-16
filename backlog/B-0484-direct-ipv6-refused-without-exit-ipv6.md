# B-0484: A direct-routed IPv6 destination is refused when the proxy exit has no IPv6

Domain: vpn
Kind: defect
Weight: cosmetic
Found: 2026-11-16, the review of B-0481 (libglitchcore 72ca37a)
Related: B-0481

## What happens

B-0481 refuses an IPv6 flow at the TUN, before the handshake, when the session's exit has no IPv6. The
routing decision is not known then: mihomo's own TUN routes only after it has accepted the connection,
and the tun2socks hook sees the destination alone. So a public IPv6 destination that a tier or a direct
app would send straight out is refused too, although the device's own network may carry IPv6.
- With fake-ip on, the default, a domain flow moves to its fake IPv4 address and still goes direct, so
  little is lost.
- With fake-ip off, with IP rules, with a browser's own DoH, or on the desktop's per-app direct path, an
  IPv6-only direct destination stops working. A dual-stack one falls back to IPv4.

## What should happen

An IPv6 flow that the routing would send direct is admitted. That needs the route decided before the
handshake: sing-tun's `PrepareConnection`, and the source endpoint passed to the tun2socks hook.
