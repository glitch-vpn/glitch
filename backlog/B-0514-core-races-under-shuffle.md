# B-0514: The core's package races under a shuffled, repeated race run

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-18, the B-0504 run (libglitchcore 18c9b2d)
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

The run's output: `C:\Users\user\AppData\Local\Temp\claude\F--projects-Glitch-VPN-mobile\9bdfd0cc-5044-4262-8215-823c7b529dd3\scratchpad\B-0504-vpn\` (`o*.txt`, `e*.txt`, `run*.txt`; a scratch folder, may be gone).

2026-11-18 night, the B-0504 loop: `TestMihomoLogBridge_KeepsMihomosLevel` fails under `-race` twice in
fifty shuffled runs — `silenceMihomoPrinter` (`internal/core/engine_mihomo.go:104`) calling mihomo's
`log.SetLevel` against `log.Debugln` read by a late `dns.batchExchange` goroutine from an earlier test.
`silenceMihomoPrinter` is production code, so the same write can race a lookup still running from the
previous session when mihomo starts again; it will keep showing in CI's race job until fixed.

## Notes

mihomo's `DisableIPv6` is a plain bool its executor writes on a config reload while lookup goroutines read
it (`component/resolver/resolver.go:32`, `hub/executor/executor.go:396`, `hub/route/configs.go:399`); the
core only reads it through mihomo's config apply.
