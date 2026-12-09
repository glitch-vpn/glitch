# B-0196: The core's mihomo is five releases behind

Domain: vpn
Kind: debt
Weight: gets in the way
Found: 2026-10-20, checking the engines for TUIC and AnyTLS
Related: B-0174, B-0175, B-0176
Milestone: B-0068 (M2)
Depends on: nothing
Size: S
Lands in: libglitchcore, then glitch_vpn_core_plugin (new ref), then this app

## What happens

`libglitchcore`'s `go.mod` pins `github.com/metacubex/mihomo v1.19.27`; upstream's latest release is
`v1.19.32` (30 Sep 2026). xray-core `v1.260327.0` is upstream's latest (`v26.3.27`). amneziawg-go is
`v0.2.15` where upstream tags `v3.1.20260828` — that is B-0176.

## What should happen

mihomo moves to its latest release before TUIC and AnyTLS land on it, and the core's tests and the
app's conformance suite pass on it. The person's rule: an engine that has fallen behind is bumped; the
dependency bot in M10 keeps it there.

## Evidence

2026-10-21: v1.19.32's `DefaultRawConfig` sets TUN `ProcessorsPerChannel: 1`, which may lower throughput on multi-core phones; not measured.

## Done

core main 18b9cfc: mihomo v1.19.32, wireguard pinned to the gVisor stack, TUN processors as before, easytier and zerotier left out of release builds; CI vets the release tags (f533794). The app follows with the pin (B-0087, B-0220).
