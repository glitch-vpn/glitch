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
go.mod lines 11 and 16 on libglitchcore main (64df37d).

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
Repository: libglitchcore, branch `b0662-engines` in `F:/projects/Glitch-VPN/libglitchcore-wt-b0662`, off main 17f5db6.
Done when: `go mod tidy` leaves no diff; the notices check passes; the coordinator's gate passes (every tag set, the
smoke suite, `service integration`, `-race`, root cgo vet, gofmt); two reviewers on other models find nothing blocking;
then the chain: push main, CI, tag, plugin pin, app pin.

## Core landed, 2026-12-06
libglitchcore `3624e22` on main, released as v0.2.40 (xray-core main of 30 Nov 2026, mihomo v1.19.34), after two rounds
(GPT in Cursor) and reviews by Claude and Gemini; plugin v0.2.42 builds against it. What the engines changed and the
core now carries: flat outbound settings; xray's native `multiplex` on VLESS and VMess only (Trojan, Shadowsocks, SOCKS
and HTTP no longer multiplex; UDP/443 is still refused when mux is asked for); freedom's `firewall` for the block and
direct tiers; and VLESS or Trojan without TLS now allowed only to a private (10/8, 172.16/12, 192.168/16, fc00::/7),
loopback or link-local address, as xray's own check: CGNAT, test-net, multicast and unspecified addresses are refused.

## Card (app step)
Goal: the app builds against plugin v0.2.42 (core v0.2.40), and its checks follow the core: `_isPrivateHost` in
`lib/data/vpn/engine_support.dart` calls an address private exactly when Go's `IsPrivate`, `IsLoopback` or
`IsLinkLocalUnicast` does (the core's `isPublicHost` in `internal/xrayconfig/transportsecurity.go` at v0.2.40), names
unchanged; `docs/map/vpn.md` says mux and XUDP apply to VLESS and VMess only, and states the address rule.
Domains: vpn — `pubspec.yaml`, `pubspec.lock`, `lib/data/vpn/engine_support.dart`, `test/data/vpn/engine_support_test.dart`,
`docs/map/vpn.md`.
Done when: a test per address class (each private, loopback and link-local range allowed; 100.64/10, 0/8, the three
test-nets, 198.18/15, 192.0.0/24, 192.88.99/24, multicast, `::` and `ff00::` refused) matching the core's own test
cases; `flutter analyze` clean; areas `--check` and the named tests pass; a walk of `AF-02/connect` on xray after the merge.

## Done
Core v0.2.40 (`3624e22`), plugin v0.2.42, the app's pin and its address rule (`da02ed57a..522af183e`), merged with the
whole suite. Walked on 6 Dec 2026 on the phone with xray: VLESS over xhttp and over gRPC connected and carried traffic
with no config error in the core's log («Xray 26.11.9 started»), a reconnect started cleanly, Auto on the provider
balanced across 24 servers with every outbound alive, and a disconnect left nothing behind; About read core v0.2.40,
Xray-Core v1.260327.1-0.20261130155309, Mihomo v1.19.34.

## Cost
Core: builder GPT-6.2 Sol in Cursor, two rounds; reviewers Claude Opus (about 338k tokens, 111 calls; recheck 390k, 23
calls) and Gemini 4 Neon High in agy. App step: builder GPT in Cursor; reviewer Claude Opus (about 88k, 29 calls).
