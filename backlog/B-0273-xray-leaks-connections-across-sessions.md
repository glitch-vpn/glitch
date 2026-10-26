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
