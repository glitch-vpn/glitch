# B-0273: xray leaves dialed connections behind across sessions

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-27, B-0270's 45-cycle run on d3c7fce1
Related: B-0270
Milestone: B-0068 (M2)
Lands in: libglitchcore

## What happens

After about 45 connect/disconnect cycles about 300 goroutines and sockets remain
(`outbound.Handler.Process` / `cnc.Connection`): a stopped xray instance does not close the connections
its outbounds dialed.

## What should happen

A stopped session leaves no goroutine or socket of its own behind; a smoke test counts them across
cycles.

2026-10-27, the B-0270 phone run on core d0c4594: about 7 sockets per session stay open (209 → 609 fds,
403 → 3158 goroutines over 57 sessions), xray's dialed connections of ended sessions; the v0.2.2 run
showed the same.

## Done

Core v0.2.4 (dc80d39 xray: the instance runs under a context its stop cancels, which ends accepted,
bridged and dialed connections; ce6a037 mihomo: its tracked flows are closed at teardown), plugin
v0.2.4, pinned by the app. Real-TUN smoke on Linux: xray 20 → 140 goroutines and 2 → 22 sockets before,
flat after; mihomo likewise. The gVisor eventfd per session remains (B-0276). Not counted on the phone.
