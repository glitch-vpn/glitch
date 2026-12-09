# B-0195: Protocols are told apart without a colour each

Domain: design
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0057, B-0137
Milestone: B-0069 (M3)
Depends on: nothing
Size: S

## What happens

K8 gives each protocol a colour of its own, but the brand and accent set is too small for vless, vmess,
trojan, ss, hysteria2, tuic, anytls, wg and awg.

## What should happen

The design proposes a scheme in the UI-kit and on K8, through the coordinator (`docs/map/design.md`).
The coordinator's first try: colour by transport family (TLS-based in blue; QUIC-based, hysteria2 and
tuic, in green; WireGuard-based, wg and awg, in yellow; shadowsocks muted), with the protocol's name
carrying the rest. The ping and protocol badges (B-0057) and the Routing Inspector's outbound colours
(B-0137) wait on it.

## Decided, 2026-10-20

The person approved colouring by transport family: TLS-based (vless, vmess, trojan, anytls) blue,
QUIC-based (hysteria2, tuic) green, WireGuard-based (wg, awg) yellow, shadowsocks muted; the name
carries the protocol.

## Done

79203c98 and the pages: K8's `PROTOCOL_COLOR` and the app's `protocolAccent` colour by transport family —
vless, vmess, trojan, anytls `accent-blue`; hysteria2, tuic `accent-green`; wg, awg `accent-yellow`; ss
`strong-muted` (`muted-fg` is the transport word's). Six advanced-home goldens redrawn.
