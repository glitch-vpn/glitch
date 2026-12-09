# B-0514: The core's package races under a shuffled, repeated race run

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-18, the B-0504 run (libglitchcore 74b16b1)
Related: B-0504, B-0505

## What happens

A full-package `-race -shuffle=on -count=3` run of `internal/core` reports two data races besides
B-0504's: `emitLog` (`internal/core/logging.go:91`) against its writer, and mihomo's `log.SetLevel`
against `silenceMihomoPrinter`. With `-count=N` (N > 1) on neighbouring tests, `TestFetchIPEcho_IPv4`,
`TestFetchIPEcho_FamilyMismatch` and `TestMihomoLogBridge_KeepsMihomosLevel` fail repeatedly, which looks
like state surviving between repeated runs. Under several shuffled processes at once,
`TestNamedTargets_LiveOnBothEngines`, `TestSetServerSelection_AGroupPickingPerConnectionIsNeverJudged`,
`TestXrayGeoFolderChange_NewFolderWithoutOldCodeStarts` and
`TestServiceEventLoopSaysReattachedOncePerResubscription` failed, likely port or CPU contention.

## What should happen

The package passes `-race -shuffle=on -count=3`; CI's race job is not a coin toss.

## How to see it

`CGO_ENABLED=1` with mingw gcc, `go test -race -shuffle=on -count=3 -tags=with_gvisor ./internal/core/`.

## Evidence

The run's output: the session's scratchpad (`o*.txt`, `e*.txt`, `run*.txt`; a scratch folder, may be gone).

2026-11-18 night, the B-0504 loop: `TestMihomoLogBridge_KeepsMihomosLevel` fails under `-race` twice in
fifty shuffled runs — `silenceMihomoPrinter` (`internal/core/engine_mihomo.go:104`) calling mihomo's
`log.SetLevel` against `log.Debugln` read by a late `dns.batchExchange` goroutine from an earlier test.
`silenceMihomoPrinter` is production code, so the same write can race a lookup still running from the
previous session when mihomo starts again; it will keep showing in CI's race job until fixed.

## Notes

mihomo's `DisableIPv6` is a plain bool its executor writes on a config reload while lookup goroutines read
it (`component/resolver/resolver.go:32`, `hub/executor/executor.go:396`, `hub/route/configs.go:399`); the
core only reads it through mihomo's config apply.

## Fixed so far

2026-11-18: the race between mihomo's log level and its lookups is gone. The core sets mihomo's
level to silent once, in `init()` of `internal/core/engine_mihomo.go`, and never writes it again;
`silenceMihomoPrinter` went (libglitchcore 331fe08, with tests pinning the silent printer and the log
bridge's own lines in 5b41274, reviewed). mihomo's own `ApplyConfig` still writes the same level on
every apply, so the write remains, but with an unchanged value. The level gates only mihomo's printer:
every event still reaches the core's log bridge. A `-race -count=50 -cpu 1,2,4 -shuffle=on` loop over
the mihomo tests ran clean, and CI on 5b41274 passed. It ships with the next core release.

Still open: `emitLog` against its writer, and the tests that fail when repeated with `-count=N`.

2026-11-23, the review of another agent's branches: shuffle seed `1795429913245535000` fails
`TestTriggerIPResolve_AsksForIPv6OncePerExit` (`exit_ipv6_test.go:240`, «timed out waiting for the
IPEvent») on main and on the branches — every test does not yet pass in any order.
