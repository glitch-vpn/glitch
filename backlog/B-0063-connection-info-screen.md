# B-0063: The Info destination draws the old panel, where the pages draw logs and the Routing Inspector

Domain: app-ui, vpn, copy
Kind: debt
Weight: gets in the way
Found: 2026-10-20, B-0040
Related: B-0040, B-0012, B-0021, B-0054
Milestone: B-0073 (M7)
Depends on: B-0079, B-0096, B-0097
Size: M

## What happens

The Info destination — on the advanced desktop and the phone; the simple desktop has none — shows
`ConnectionInfoPanel`. The pages' flow I («Сведения о подключении»,
frames IP1–IP3 on the advanced desktop and IM1–IM5 on the phone) adds the logs and the Routing
Inspector, each with a detail panel. The app has none of them.

## What should happen

The destination is built from the pages, starting with the connection strip and card (K22). On the
advanced desktop it is the strip under the window header; on the phone, the card on the Info screen
(IP1-IP3, IM1). It shows the server, the time, the protocol, the traffic, the status and the balancing
pool. IPv4 and IPv6 sit in two labelled slots, and each takes `connectionInfo.address.*` when there is
no address. `ConnectionInfoPanel` goes.

## Notes

The uncommitted Figma-era `ConnectionInfoScreen` is on `wip/old-figma-ui` for reference (B-0012).

## Scope, 2026-10-20

This card is now the destination and K22 only. The rest of flow I is its own cards under B-0073: the
copy B-0135, the logs B-0136, the Routing Inspector B-0137, the record details B-0138, the phone's
Info screen B-0139, and the redaction of Share and Copy JSON B-0140.

## Evidence

2026-10-21, the golden pass after B-0018/B-0019: `screen_mobile-connected_*.png`: the connection table has zebra rows, «IPv4:» alone carries a colon, and «Connected» is in `fg` where the pages draw `accent-green`.

2026-10-26, the golden pass after the add flow: `screen_mobile-connected_*` still draws the zebra rows and has no IPv6 row (K22: Provider, Server Name, Country, Protocol, IPv4, IPv6, Downloaded, Uploaded, Duration, rows of 24, no fill).
