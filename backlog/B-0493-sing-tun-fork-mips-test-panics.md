# B-0493: A test of the sing-tun fork panics on every base

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-17, B-0246's fork run
Related: B-0492, B-0246

## What happens
`TestMipsWindowsReadFailureExitsReadLoop` panics with a nil `SetRXChecksumOffload` on every base,
upstream's v0.4.28 included, so `go test ./...` in the fork never passes whole.

## What should happen
The test passes, or is built only where its target is.

## How to see it
In `glitch-vpn/sing-tun` on `glitch`: `go test -run TestMipsWindowsReadFailureExitsReadLoop ./...`.

## Notes
Upstream's own test; check whether metacubex fixed it later before patching the fork.
