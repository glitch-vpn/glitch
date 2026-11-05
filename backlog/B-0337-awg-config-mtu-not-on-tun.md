# B-0337: An AmneziaWG config's MTU does not reach the phone's tun

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-04, the AmneziaWG phone walk on core v0.2.10 (Redmi Note 10 Pro, MIUI)
Related: B-0246

## What happens

A pasted AmneziaWG config with `MTU = 1280` connects and carries traffic, but Android registers `tun0`
with MTU 1420, the same with the config pasted and as a `wireguard://` link with `mtu=1280`.

## What should happen

The tunnel honours the config's MTU end to end: either the tun the app opens carries it, or the core
is shown to clamp inside its own stack so that a packet between 1281 and 1420 bytes is neither
dropped nor silently fragmented. Which of the two is true is the first thing to establish.

## How to see it

Add an AmneziaWG config with `MTU = 1280` on the phone, connect, then
`adb shell ip link show tun0` (or the `Established … on tun0` line and `dumpsys connectivity`).

## Evidence

2026-11-04: tun0 MTU 1420 in both sessions; https through the tunnel worked (generate_204 in
0.2–0.8 s), so small and ordinary traffic is unaffected. `docs/map/vpn.md` names a per-session MTU but
not where a config's MTU goes.

## Notes

Not yet known whether the awg engine runs over the tun directly (then 1420 is wrong for this server) or
behind a userspace stack that clamps. A large-packet test (`ping -s 1300 -M do` through the tunnel)
tells them apart.

2026-11-05, the awg-against-mihomo measurement on d3c7fce1: a config asking for MTU 1280 registered the
tunnel with 1420 on both awg and mihomo. Many awg connections stalled about 4.2 s (TCP retransmit
timeouts); not proven to come from the MTU.
