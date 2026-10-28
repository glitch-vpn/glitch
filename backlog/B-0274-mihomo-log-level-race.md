# B-0274: mihomo's log level races its own logging under the race detector

Domain: vpn
Kind: debt
Weight: cosmetic
Found: 2026-10-27, B-0270's `-race` run (it fails the same way on d96c003)
Milestone: B-0068 (M2)
Lands in: libglitchcore

## What happens

`go test -race` fails in `TestMihomoBridge_AnswersTheAppsDNSInProcess`: mihomo's `log.SetLevel` races its
own logging goroutines.

## What should happen

The core sets mihomo's level once, before any of its goroutines run, or the test isolates it; the core
package passes `-race` whole.

2026-10-28, a Docker `-race` run of libglitchcore main (go1.27.3): five `internal/core` tests fail the
same on main and on a branch — `TestMihomoBridge_CarriesTCPAndUDP`, `…_AnswersTheAppsDNSInProcess`,
`…_ForceProxyFlowsTakeTheProxy`, `TestMihomoStart_ReplacesTheInstanceOfAStoppedSession` (mihomo's
`log.go` and `executor.go`) and `TestXrayStart_ReplacesTheInstanceOfAStoppedSession` (xray, not yet
looked at). CI runs without `-race`, so none of them gate a release today.
