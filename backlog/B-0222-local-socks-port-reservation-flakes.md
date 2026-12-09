# B-0222: The core sometimes cannot reserve a local SOCKS port and refuses the start

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-21, core lanes A and B-0221's test runs
Related: B-0065
Milestone: B-0068 (M2)
Size: S
Lands in: libglitchcore

## What happens

`pickLocalSocksPort` (`internal/xrayconfig/socks.go:44-70`) gives up after 128 attempts with «unable to
reserve a TCP+UDP-bindable local socks port». Seen once each in two full test runs under parallel load
(`TestApplyDNS_FakeIPBuilds`, and three loopback-listener tests), not reproduced in reruns. If a real
start hits it, the connect fails for no reason the user can act on.

## What should happen

The port is reserved in a way that cannot run out of attempts (bind port 0 for TCP, then the same port
for UDP, retrying on the pair's collision only), and the tests no longer flake.

## Evidence

2026-10-21, the review of lane A2: a Windows UDP exclusion block here spans 200 ports (64753-64952), more than the 20 tries of the smoke harness's `freePort` (`internal/smoke/smoke_test.go:46`); two smoke tests failed on it and passed rerun. Both pickers need a reservation that cannot run out.

## Done

core main 2c8d8e9: The test harness and the one Windows test pick ports through `internal/loopbackport`, which a UDP exclusion block cannot exhaust; the core itself no longer picks a port since the in-process bridges. Reviewed with the core's style and safety briefs.
