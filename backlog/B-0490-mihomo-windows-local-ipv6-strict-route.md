# B-0490: On Windows, native mihomo on a host without global IPv6 blocks local IPv6

Domain: vpn
Kind: defect
Weight: cosmetic
Found: 2026-11-17, B-0246's review, core b0246/one-tun-per-variant
Related: B-0246

## What happens

With mihomo on its own TUN on Windows, the adapter's strict route blocks every outgoing IPv6 for every
process but the core when the TUN has no IPv6 address. mihomo leaves its TUN without one when IPv6 is
off or the host has no global IPv6. The fork's `StrictRouteLocalNetworksDirect` lets link-local, unique
local and multicast IPv6 pass (DNS to them still held) when local networks go direct, and xray's TUN sets
it; mihomo builds its sing-tun options itself (`listener/sing_tun/server.go`) and has no field for it.
So on such a host, with local networks direct, a LAN device reached over IPv6 alone is unreachable on
mihomo. IPv4 on the LAN works.

## What should happen

Local IPv6 passes on mihomo as on xray when local networks go direct.

## Notes

Ways in: a process-wide default in the sing-tun fork that `tun.New` reads and the core sets before
mihomo starts its TUN (a new fork tag), or a field in mihomo's TUN inbound (a mihomo fork). Confirm on the
elevated walk (M12) that the block is real before choosing.
