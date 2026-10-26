# B-0215: The core's loopback listeners still relay UDP and answer DNS for anonymous local clients

Domain: vpn
Kind: defect
Weight: blocks a release
Found: 2026-10-21, core lane C building B-0065
Related: B-0065
Milestone: B-0068 (M2)
Size: M
Lands in: libglitchcore, then glitch_vpn_core_plugin (new ref)

## What happens

B-0065 gates TCP on the core's own listeners with per-session credentials. UDP is not gated: mihomo's
bridge mixed port (`internal/mihomoconfig/mihomoconfig.go:126`) and force-proxy listener (`:179`) take
SOCKS5 UDP with no auth check (mihomo `listener/socks/udp.go:76`), on Windows by default; xray's
tun2socks and force-proxy inbounds (`internal/xrayconfig/socks.go`, `UDP: true`) filter UDP by source
IP only (xray `proxy/socks/udpfilter.go`), so after tun2socks's first associate from 127.0.0.1 every
local app passes, on Android. mihomo's bridge DNS listener (`mihomoconfig.go:362`, Windows bridge,
fake-ip) takes no credentials. The credentials stay out of logs only because tun2socks runs at
«warning»: it logs the full proxy URL at Info (`engine/engine.go:261`), held by
`CapTun2socksLogLevel` for xray and a hard-coded level in `engine_mihomo_bridge_multi.go`.

## What should happen

No local process but the session's own reaches the engines over UDP or DNS: an association check in
the engines, or a bridge that is not SOCKS (tun2socks dialling the engine in-process). The log-level
cap is enforced on every path with a test.

## Notes

2026-10-21, the security review of lane C: measured that xray relays an anonymous SOCKS5 UDP datagram
after any authenticated associate (tun2socks associates from 127.0.0.1 on the first UDP flow), and that
mihomo's mixed port relays anonymous UDP with no associate; the bridge DNS listener answered an
anonymous query. Also: the «refuse after the session ends» guard reads the generation when the dial is
built (`engine_mihomo.go:388`, `xray.go:422`), not when the session started; pass the start's mark in.
`TestXrayLoopbackInbounds_RefuseAnonymousClient` does not run `requireHTTPConnectRefusesAnonymous`.

## Done

core main 4a6d49f to 1955346 (2026-10-21): in TUN mode tun2socks hands every flow to the engine in
process (`inprocess://engine`), so the engines open no local listener at all and no DNS listener; every
bridge flow and the core's own dials refuse once their session's start was superseded; proxy mode with
credentials carries TCP only on both engines. Reproduced each gap first; core-safety reviewed twice.
TUN mode not yet walked on a device: the core tag waits on that walk (B-0104). This card and B-0065
move out of `private/` when the release carrying them is out.
