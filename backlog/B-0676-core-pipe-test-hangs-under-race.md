# B-0676: A core service test hung for ten minutes under the race detector once

Domain: vpn
Kind: debt
Weight: gets in the way
Found: 2026-12-06, the core gate on B-0667's branch (`b6c8473`), `go test -race -p 2 -tags=with_gvisor ./internal/...`
Related: B-0665

## What happens
`TestServiceDialChecksThePipeIsServedByTheServiceProcess` in `internal/core` ran 9 min 52 s and the package hit Go's
10-minute test timeout under `-race`. Run alone under `-race` it passes in about a second (twice), and the whole package
under `-race` passed in 114 s right after. Another builder's Flutter tests ran on the machine at the time.

## What should happen
The test cannot hang: it bounds every wait on the pipe with its own deadline and fails with what it was waiting for.

## How to see it
`go test -race -count=20 -tags=with_gvisor ./internal/core/ -run TestServiceDialChecksThePipeIsServedByTheServiceProcess`
on a loaded Windows machine; the installed Glitch VPN service may matter (it serves a pipe of its own).

## Evidence
The gate's log: `panic: test timed out after 10m0s … running tests: TestServiceDialChecksThePipeIsServedByTheServiceProcess (9m52s)`.
