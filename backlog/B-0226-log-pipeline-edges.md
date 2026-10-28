# B-0226: The core's log pipeline has a few edges left after its rework

Domain: vpn
Kind: debt
Weight: cosmetic
Found: 2026-10-21, core lane B (B-0092 to B-0096)
Related: B-0092, B-0093, B-0094, B-0222
Milestone: B-0068 (M2)
Size: S
Lands in: libglitchcore

## What happens

- `internal/xrayconfig/loglevel.go:22`: connect logLevel 0 maps xray to «silent», which xray reads as
  warning; the app never sets logLevel, so xray logs at warning.
- `internal/core/tun2socks_log.go:24`: swapping tun2socks' logger races with gVisor reading it (benign,
  but `-race` flags it); the `[STACK]` line carrying the proxy URL goes to tun2socks' own stderr before
  the swap, so `CapTun2socksLogLevel` must stay.
- The mihomo bridge writes to stdout synchronously; an undrained stdout pipe on Linux would block
  mihomo's logging. Rejected inspector rows carry no inbound.
- `engine_mihomo_traffic.go`: rx can step back by one chunk; nothing takes deltas today.
- `TestApplyDNS_FakeIPBuilds` (`internal/xrayconfig/dns_test.go:164`) flakes on a port pick (B-0222).

## What should happen

Each is fixed or written down where the code is, as its own small change.

## Done

Released in core v0.2.7, plugin v0.2.7; the app pins it.
