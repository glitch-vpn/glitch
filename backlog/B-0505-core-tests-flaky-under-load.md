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

## Notes
The fd count reads the whole process's descriptors, so another test's sockets closing mid-count can move
it; the live tests wait on real sockets with fixed timeouts. Not looked at beyond the failure lines.

## Evidence, 2026-11-18

`TestXrayTunLayer_LeavesNoEventfdsOrFdsAcrossSessions` failed in CI on 9884dbb (run 44213463403, «xray-only
(no_mihomo), main»): «open fds went from 22 to 20 over 25 sessions». It fails on any change, but a leak is
growth; the count before it varies from run to run (19 and 23 in four full no_mihomo runs in WSL, all
passing), so another test's descriptors closing during its count make it fail. It should fail on growth only.
