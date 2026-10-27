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
