# B-0228: mihomo's TUN never answers AAAA, so IPv6 travels only for literals

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-21, plugin lane P2 on the phone
Related: B-0101, B-0102, B-0103
Milestone: B-0068 (M2)
Size: S
Lands in: libglitchcore

## What happens

`applyTun` leaves `raw.DNS.IPv6=false` and sets no `fake-ip-range6`
(`internal/mihomoconfig/mihomoconfig.go:380-418`), so with mihomo a name never resolves to IPv6 inside the
tunnel.

## What should happen

`DNS.IPv6 = !DisableIPv6` with a v6 fake-ip range, measured on the phone with a dual-stack name.

## Done

Released in core v0.2.7, plugin v0.2.7; the app pins it.
