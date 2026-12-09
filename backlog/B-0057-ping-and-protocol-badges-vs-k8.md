# B-0057: The ping and protocol badges draw colours K8 does not

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-10-20, B-0007; `lib/core/ui/badges/ping_badge.dart`, `lib/core/ui/badges/protocol_badge.dart`
Related: B-0007, B-0018
Milestone: B-0071 (M5)
Depends on: B-0018, B-0195
Size: S

## What happens

`PingBadge` draws a high ping and an unmeasured server in `accentPink`. `ProtocolBadge` draws ss and
trojan in `strongMuted` on a filled `surface3` badge.

## What should happen

K8 on the Cross-platform page (`design/cross-platform/kit-servers.jsx`, `system.jsx:621-628`):
- **Ping:** `accent-green` up to and including 150, `accent-yellow` up to 500, `danger` above, and
  «n/a» in `danger`.
- **Protocol:** plain text in the protocol's colour, with no badge — vless, ss and trojan in blue,
  hysteria2 in green, wg in pink and awg in yellow.

Branch `parked/B-0007-slot-formats` holds both as functions, `pingGradeColor` and `protocolAccent`.
The widgets draw from those, and the copy each widget keeps today goes.

## Notes

The ping and server-row goldens move. Look at each in a light theme.

## Evidence

2026-10-21, B-0018: `ProtocolBadge` still separates with «•», which the pages ban, and fills a chip where K8 draws plain `code-s`.

## Done

The ping half already matched K8 on oss; d66fff14 removes the filled protocol badge nothing drew, and
79203c98 colours the protocol line by transport family as B-0195 decided and K8 now draws.
