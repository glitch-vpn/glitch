# B-0276: Each xray or mihomo connect leaves one eventfd open

Domain: vpn
Kind: defect
Weight: cosmetic
Found: 2026-10-27, the review of B-0270 (real-TUN run: the process gained one fd per cycle, 8 → 37 in 30)
Related: B-0270, B-0273
Milestone: B-0068 (M2)
Lands in: glitch-vpn/tun2socks, then libglitchcore

## What happens

gVisor's `fdbased.New` creates a stop eventfd for each dispatcher (`stopfd.New()`,
`packet_dispatchers.go:168/250`) and nothing in `fdbased` or `stopfd` closes it, so every connect on an
fd-based TUN (Android's xray and mihomo; awg does not use it) leaves one `anon_inode:[eventfd]` open.
It predates the B-0270 fix; it matters only after thousands of cycles in one process.

## What should happen

The fork's FD wrapper closes the dispatcher's stop eventfd once `Attach(nil)` has stopped it (or the
fix lands upstream in gVisor), and a test counts the process's fds across cycles.

2026-10-27, the awg walk on d3c7fce1 (core v0.2.4): one `anon_inode:[eventfd]` per session on awg too
(12 → 32 after 20 sessions, 50 after 38) and on xray (50 → 55 over 5); awg does not use gVisor's fdbased,
so the gVisor stopfd may not be the only cause — the plugin's engine start through `Isolate.run`
(b8fb208), amneziawg-go's device, or the service are candidates. Count per engine before and after
each, on the phone.

## Cause, 2026-10-27

On xray through the tun2socks bridge, measured on d3c7fce1 with strace: one `eventfd2(0, EFD_NONBLOCK)`
per connect, from a Go thread, polled with `/dev/tun` by the dispatcher — gVisor's
`stopfd.New()` (`pkg/tcpip/link/stopfd/stopfd.go`), made per inbound dispatcher in `fdbased`. `Stop()`
writes it and the dispatch goroutine exits; nothing closes it (`StopFD` has no `Close`, `endpoint.Close`
is empty, the fork's `FD.Close` closes only the tun fd). The count rises by one per connect and never on
disconnect; nothing in the plugin, Dart or Java makes an eventfd per session. awg does not go through
gVisor and amneziawg-go makes no eventfd, so its rise seen earlier is unexplained until an awg session
is traced the same way.

## xray, done 2026-10-28

tun2socks v2.7.4 closes each inbound dispatcher's stop eventfd; core v0.2.5 and plugin v0.2.5 take it,
and the app pins it (85f24710). On d3c7fce1, eleven connect/disconnect cycles on the Glitch VPN pool
(vless, xray): 10 eventfds idle, 11 while connected, back to 10 after every disconnect. Left: the awg rise
seen on 2026-10-27, which does not go through gVisor — trace an awg session with strace
(`eventfd2`) the same way.

## The awg rise, 2026-10-28

An awg config under Auto runs on mihomo (its WireGuard outbound), and on Android mihomo uses its own
sing-tun with the gVisor stack, not the tun2socks bridge. Measured on d3c7fce1 with core v0.2.5: +1
eventfd per connect, 0 per disconnect (10 → 20 over ten cycles); strace names `eventfd2(0, EFD_NONBLOCK)`
from the dispatcher thread, never closed. Cause: `metacubex/sing-tun@v0.4.28` `NativeTun.NewEndpoint`
builds `fdbased.New` from `metacubex/gvisor`, whose `stopfd` is the same never-closed eventfd; sing-tun's
`GVisor.Close()` only detaches. The pinned awg engine (`awg_android.go`, amneziawg-go) makes none, by
reading. Fix: a fork of `metacubex/sing-tun` (or of `metacubex/gvisor`) closing the dispatchers' stop fds
on close, as tun2socks v2.7.4 does, wired in by `replace`; or the bridge on Android
(`GLITCH_MIHOMO_ANDROID_BRIDGE=1`), which has the fix but trades the reason sing-tun was chosen there.

2026-10-28, the person: the fork goes ahead (`glitch-vpn/sing-tun`, created). The bridge is not an
option on Android: historically mihomo left the tun2socks bridge there because fake-ip stopped resolving
addresses through it, not mainly for the `packages.xml` block the core's comment names.

## Done

Core v0.2.6 takes `glitch-vpn/sing-tun` v0.4.28-glitch.1, which closes the gVisor stack's stop eventfd
on close; plugin v0.2.6; app 9d30ab6e. On d3c7fce1: ten cycles on an awg config under Auto (mihomo) and
five on the Glitch VPN pool (xray) — 10 idle, 11 while connected, 10 after every disconnect. The pinned
awg engine (amneziawg-go) makes no eventfd by reading; not measured, since the app has no control to pin it.
