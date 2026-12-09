# B-0665: A core test reads the access log before the flow's own line arrives

Domain: vpn
Kind: debt
Weight: gets in the way
Found: 2026-12-06, libglitchcore CI run 47646676225 on `bd2c329` (job "xray-only (no_mihomo), tun2socks"),
`internal/core/xray_sniff_access_test.go:69`
Related: B-0460

## What happens
`TestXrayAccessTarget_NamesTheSniffedDomain` takes the last access line right after its fake-IP flow and fails when
the fake DNS query's own line (`from DNS accepted udp:127.0.0.1:1 [dns-direct >> proxy]`) is still the last one: xray
records the flow's line a moment later. One CI job of six failed on it; the rerun and local runs passed.

## What should happen
The test waits, with a deadline, for a line naming the flow's target instead of reading the last line at once.

## How to see it
Run `go test -count=20 -tags="with_tun2socks with_gvisor no_mihomo" ./internal/core/ -run TestXrayAccessTarget_NamesTheSniffedDomain`
on a loaded machine.

## Evidence
CI log: `xray_sniff_access_test.go:69: fake-IP flow: access message "from DNS accepted udp:127.0.0.1:1 [dns-direct >> proxy]" does not name the domain`.

## Notes
The test predates Core B (`bfafd1b`, `06c8872`); Core B did not change it.
