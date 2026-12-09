# B-0505: Core tests fail when several compositions run at once

Domain: vpn
Kind: debt
Weight: cosmetic
Found: 2026-11-18, B-0486's core builders and reviewers, running the six compositions' gates in parallel in WSL
Related: B-0495, B-0504

## What happens
With several `go test ./internal/...` runs at once, these fail now and then and pass alone and on reruns:
`TestXrayTunLayer_LeavesNoEventfdsOrFdsAcrossSessions` («open fds went from 21 to 19», no_mihomo),
`TestNamedTargets_LiveOnBothEngines/xray` («echo saw EOF», tun2socks under `-race`),
`TestXrayAccessTarget_NamesTheSniffedDomain` and `TestXraySniffing_LocalNetworksStayDirect` (tun2socks).
None has failed in CI yet.

## What should happen
Each passes under load, or says what it needs (no parallel runs) and the gate scripts respect it.

2026-11-18: `TestSmoke_HotspotSharingOnBesideProxySession` failed in a full local smoke run at libglitchcore 8c7673f (v0.2.29) after 30 s, `[Xray] Failed to start: … failed to open geoip.dat` (a smoke temp assets folder without geoip.dat), and passed alone with and without the change under test; two full smoke runs on the same day's earlier commits passed.

## Notes
The fd count reads the whole process's descriptors, so another test's sockets closing mid-count can move
it; the live tests wait on real sockets with fixed timeouts. Not looked at beyond the failure lines.

## Evidence, 2026-11-18

`TestXrayTunLayer_LeavesNoEventfdsOrFdsAcrossSessions` failed in CI on 483298f (run 44213463403, «xray-only
(no_mihomo), main»): «open fds went from 22 to 20 over 25 sessions». It fails on any change, but a leak is
growth; the count before it varies from run to run (19 and 23 in four full no_mihomo runs in WSL, all
passing), so another test's descriptors closing during its count make it fail. It should fail on growth only.

The cause, found 2026-11-18 (core d2de7a3): the test before it, `TestXrayTunLayer_CarriesTCPOverThePlatformsFd`,
left xray's outbound socket, the echo server's socket and a splice-pool pipe (closed by a GC finalizer) to
close late, and destroyed nothing of its app-side stack. Pinned to 2 CPUs in WSL the pair failed 15 runs in
30, at f827812 too; d2de7a3 destroys the stack, closes its end and waits for its files to settle (0 in 40).
The other `TestXrayTun_*` tests that echo through `tcpEcho` leave the same late closes and would move the
count again if they came to run just before it.

Also in CI on d2de7a3 (run 44218960550, «xray-only (no_mihomo), tun2socks»):
`TestSetServerSelection_TheFirstServerAGroupNamesAsksIPv6Again` — «state right after the group named its
server = 3, want pending» (`exit_ipv6_test.go:299`). It reads the state right after `setServerSelection`
starts the new echo, which can already have answered; the test beside it holds the echo with
`beforeV6Fails` before it reads. It came in with 500c475 (2026-11-16).
