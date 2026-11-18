# B-0504: A core test's cleanup races mihomo's resolver under -race

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-17, the core's CI on 7a53bcd (B-0503's release), `libglitchcore/internal/core/resolution_mihomo_test.go:43`
Related: B-0495

## What happens
`TestIsResolutionFailure_RecognisesWhatMihomosDialerReturns` failed CI's race-detector job in the
`full (xray+mihomo), tun2socks` composition: its cleanup restores `mihomoResolver.DisableIPv6` while a
goroutine mihomo's `dns.batchExchange` started (`picker.Go` → `DNSDialer.DialContext` →
`dialer.parseAddr` → `resolver.LookupIPWithResolver`, `resolver.go:165`) still reads it. The test's second
case answers AAAA 300 ms late, so that exchange outlives the test. The same commit's other compositions
passed, and the test came in with 2fb8e94 (2026-11-16); B-0503 did not touch it.

## What should happen
The test passes under `-race` every run: it waits for mihomo's exchanges to end before restoring the global,
or does not change the global at all.

## How to see it
CI run 44186808488, job «full (xray+mihomo), tun2socks», step «Test (race detector)». Locally in WSL:
`go test -race -tags=with_tun2socks -run TestIsResolutionFailure_RecognisesWhatMihomosDialerReturns -count=20 ./internal/core/`.

2026-11-18: again on libglitchcore 982b51c (CI run 44288034339, job «full (xray+mihomo), main», race detector), a change that touched only the hotspot's WFP filter; every other job passed.

2026-11-18, later: again on libglitchcore a6a24d0 (CI run 44341920970, «full (xray+mihomo), main», race detector, `WARNING: DATA RACE`), a commit about the Windows adapter keeper; rerun.
