# B-0504: A core test's cleanup races mihomo's resolver under -race

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-17, the core's CI on f827812 (B-0503's release), `libglitchcore/internal/core/resolution_mihomo_test.go:43`
Related: B-0495

## What happens
`TestIsResolutionFailure_RecognisesWhatMihomosDialerReturns` failed CI's race-detector job in the
`full (xray+mihomo), tun2socks` composition: its cleanup restores `mihomoResolver.DisableIPv6` while a
goroutine mihomo's `dns.batchExchange` started (`picker.Go` → `DNSDialer.DialContext` →
`dialer.parseAddr` → `resolver.LookupIPWithResolver`, `resolver.go:165`) still reads it. The test's second
case answers AAAA 300 ms late, so that exchange outlives the test. The same commit's other compositions
passed, and the test came in with 500c475 (2026-11-16); B-0503 did not touch it.

## What should happen
The test passes under `-race` every run: it waits for mihomo's exchanges to end before restoring the global,
or does not change the global at all.

## How to see it
CI run 44186808488, job «full (xray+mihomo), tun2socks», step «Test (race detector)». Locally in WSL:
`go test -race -tags=with_tun2socks -run TestIsResolutionFailure_RecognisesWhatMihomosDialerReturns -count=20 ./internal/core/`.

2026-11-18: again on libglitchcore bd8274c (CI run 44288034339, job «full (xray+mihomo), main», race detector), a change that touched only the hotspot's WFP filter; every other job passed.

2026-11-18, later: again on libglitchcore 99f62b9 (CI run 44341920970, «full (xray+mihomo), main», race detector, `WARNING: DATA RACE`), a commit about the Windows adapter keeper; rerun.

## Done, 2026-11-18

Cause, read from the race's two stacks (run 44288034339) and mihomo v1.19.33's source, not reproduced in
any local loop: mihomo's resolver asks for A and AAAA in separate goroutines and leaves the second
running when the first settles (`dns/resolver.go:77`); one the scheduler had not started by the test's
end read `DisableIPv6` as it dialed the name server, against the test's cleanup restoring it. The test now
waits until its name server has read both queries before it cancels and restores (libglitchcore 74b16b1,
test only; a hundred shuffled race runs at several CPU counts pass). If it comes back in CI, set the flag
once in `TestMain` and never restore it. Other races the same run found: B-0514.

Cost: one domain-dev (Sonnet) 102k tokens, 32 calls, 23 minutes; the coordinator read the diff.

## Reopened, 2026-11-18 evening

The race came back with the fix in: CI run 44359852940 on libglitchcore a335362 (which holds 74b16b1),
«full (xray+mihomo), main», `WARNING: DATA RACE` in the same test. Next, as the fix's author proposed: set
`DisableIPv6` once for the package (`TestMain`) and never restore it, so no write races mihomo's late
lookup goroutine; read the new race report's stacks first.

## Done again, 2026-11-18 night

The race report of run 44359852940 named the same pair: the test's cleanup restoring
`mihomoResolver.DisableIPv6` (`resolution_mihomo_test.go:71`) against a late mihomo lookup goroutine
reading it (`resolver.go:165` under `batchExchange`); the first fix's wait did not order them. The
package now sets the switch once, in an `init` beside the tests (`internal/core/mihomo_resolver_test.go`,
`!no_mihomo`), and no test writes it; the wait went with the write (libglitchcore 8fbfe27, test only). A
50-run race loop at 1, 2 and 4 CPUs, shuffled, passes on the resolution, echo and mihomo tests; the full
package passes under `-race`. The loop's other failure is B-0514's `log.SetLevel` race.

Cost: domain-dev (Sonnet) 81k tokens, 16 calls, 15 minutes; the coordinator read the diff.
