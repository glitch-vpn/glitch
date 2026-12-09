# B-0495: The link relay's close test fails one run in three

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-17, B-0246's core run, `libglitchcore/internal/linkrelay`
Related: B-0246, B-0242, B-0504, B-0505

## What happens
`TestRelayCloseEndsLiveConnectionsAndReleasesTheLinkOnce` fails about 3 runs in 8 in WSL; the rest of
the package passes.

## What should happen
It passes every run, or the race it catches in the relay is fixed.

## How to see it
In WSL, in the core: `go test -count=8 -run TestRelayCloseEndsLiveConnectionsAndReleasesTheLinkOnce ./internal/linkrelay`.

## Notes
Not looked at: whether the test waits on timing or the relay releases the link twice under a race.
Read the failure before choosing.

## Evidence, 2026-11-17

Failed once more in a full parallel `go test ./internal/...` run in WSL (B-0496's core gate), with only
`[relay] open/closed on fake` lines before FAIL; passed twice alone right after.

Failed again ("the listener still accepts", `relay_test.go:267`) in B-0503's `with_tun2socks no_xray` gate run in WSL;
passed 2 of 3 reruns with `-count=1`.

2026-11-18, B-0486's core review: fails 2 runs in 10 at the core's f827812 under parallel load (4 in 10 on
the hotspot branch); `linkrelay` does not import `internal/core`.
