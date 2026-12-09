# B-0694: A core test races a lookup left running by the test before it

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-12-09, the coordinator, the core's CI on main at 0e1580a (B-0682), run 48255882402
Related: B-0682

## What happens
`TestFetchIPEchoRetrying_EndsWithTheSession` (`internal/core/exit_ipv6_test.go:829`) sets the package variable
`echoResolveRetryDelay` while a goroutine of an earlier test still reads it in `fetchIPEchoHost`
(`ipresolve.go:365`), started by `triggerIPResolve` → `fetchExternalIPs` (`ipresolve.go:203`, `:233`). The race
detector fails the run. `stopIPResolve` in that earlier test's cleanup cancels the fetch but does not wait for its
goroutine. B-0682 touched none of this code; the race showed on its push and passed on a rerun of the job.

## What should happen
A test that swaps `echoResolveRetryDelay` never meets a fetch from another test: `stopIPResolve` waits for the
fetch goroutines it started, or the delay reaches `fetchIPEchoHost` as a parameter rather than a package variable.

## How to see it
`go test -race -count=20 -tags=with_gvisor -run 'IPEcho|IPResolve' ./internal/core` in the core.
