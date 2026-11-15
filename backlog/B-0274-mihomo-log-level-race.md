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

## Core side, 2026-10-28 (a82357e, unreleased)

`go test -race ./internal/...` passes whole and runs in CI. The xray test's race was the test's own
hook rewritten under a leftover stop goroutine (hooks now installed once). The mihomo races are inside
mihomo v1.19.33: `executor.ApplyConfig` writes package globals (the log level, `resolver.DefaultHostMapper`,
the auth and IP-filter prefixes) under its own lock while its goroutines read them without one — no
core-side happens-before can fix that. The seven tests that run a live mihomo skip under `-race`
(`internal/core/race_test.go` says why), so the core's mihomo bridge and session code has no race
coverage. Left: report the races upstream to MetaCubeX/mihomo.
The review of a82357e measured the racing globals as multi-word (slice headers, an interface), so a torn
read can panic a mihomo goroutine at a stop or reconnect; the comment in `race_test.go` must not call
them tolerated, and the report upstream should ask for `atomic.Pointer`.

## Done in the core

Core v0.2.6 (a82357e, 4dc0e4e): `go test -race ./internal/...` passes and runs in CI; the five tests
that apply a mihomo config twice skip under `-race` for mihomo's own races. Left: report those races to
MetaCubeX/mihomo (`atomic.Pointer` for the globals `ApplyConfig` writes).

## Done

2026-11-15: nothing left in the core. `log.level` is a plain package variable in mihomo v1.19.33: `executor.ApplyConfig` writes it under its own mutex on every start and stop, and mihomo's goroutines read it unlocked (`log.go:58,79,83`, `executor.go:87`); no lock the core owns can cover mihomo's readers, and setting it earlier changes nothing. The core skips the live-mihomo tests under `-race` since v0.2.6 (`internal/core/race_test.go`, `skipWhereMihomoRaces`); with the skip removed the race comes back intermittently, in mihomo. The remainder is upstream (an atomic `log.level` in MetaCubeX/mihomo); an upstream report is the person's call.

The person, 2026-11-15: no upstream issue in MetaCubeX/mihomo.
