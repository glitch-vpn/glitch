# B-0662: Update xray-core and mihomo in the core

Domain: vpn
Kind: debt
Weight: gets in the way
Found: 2026-12-05, the person
Related: B-0460

## What happens
libglitchcore pins xray-core at an untagged main commit of 2026-10-21
(`v1.260327.1-0.20261021115930-1b1647cd9ddf`) and mihomo at v1.19.33. On 5 Dec 2026 xray-core's main had moved to
2026-11-30 (`v1.260327.1-0.20261130155309-919d0ae8eb54`, no newer tag since v1.260327.0) and mihomo had v1.19.34.

## What should happen
Both engines at their latest release (xray-core: its latest main commit while no newer tag exists), with the core's
forks that sit under them (`glitch-vpn/sing-tun`, `glitch-vpn/tun2socks`) still matching, the third-party notices
regenerated, and the core's gate, smoke suite and CI matrix green. Then the usual chain: tag, plugin pin, app pin.

## How to see it
`go list -m -u github.com/xtls/xray-core github.com/metacubex/mihomo` in a libglitchcore checkout, and
`go list -m -json github.com/xtls/xray-core@main` for xray-core's main.

## Evidence
go.mod lines 11 and 16 on libglitchcore main (98dee25).

## Notes
Take it after B-0460's Core B lands on main and before its Core C (mihomo), so Core C builds on the new mihomo.
Core B did not touch go.mod. Read both engines' changelogs for changed config fields (xray's xhttp `extra`, mihomo's
proxy and DNS options): a renamed or dropped field is a parser change in `internal/xrayconfig` or
`internal/mihomoconfig`, with a test.

## Card
Goal: xray-core at its latest main commit (no tag after v1.260327.0) and mihomo at its latest release, with
`glitch-vpn/sing-tun` and `glitch-vpn/tun2socks` still matching what they wrap, every changed config field the engines'
changelogs name carried by `internal/xrayconfig` and `internal/mihomoconfig` with a test, the third-party notices
regenerated (`make notices` or its `go run ./tools/gonotices …` line), and the core's gate and CI matrix green.
Out of scope: mihomo's xhttp `extra` (B-0667, next, on the new mihomo); B-0460's Core C.
Repository: libglitchcore, branch `b0662-engines` in `F:/projects/Glitch-VPN/libglitchcore-wt-b0662`, off main c792ce0.
Done when: `go mod tidy` leaves no diff; the notices check passes; the coordinator's gate passes (every tag set, the
smoke suite, `service integration`, `-race`, root cgo vet, gofmt); two reviewers on other models find nothing blocking;
then the chain: push main, CI, tag, plugin pin, app pin.
