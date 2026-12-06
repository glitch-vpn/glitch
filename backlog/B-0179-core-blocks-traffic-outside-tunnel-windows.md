# B-0179: The core blocks traffic outside the tunnel on Windows

Domain: vpn, platform
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0186, B-0187, B-0188
Milestone: B-0068 (M2)
Depends on: nothing
Size: L
Lands in: libglitchcore, glitch_vpn_core_plugin, then a new ref here

## What happens

The core has no firewall or WFP code, so on Windows traffic leaves outside the tunnel whenever the
tunnel is down. On Android the system's lockdown does this (B-0152).

## What should happen

A WFP filter in the core, turned on by an `EngineStart` opts key, that lets out only the tunnel and the
server's own address while the switch is on, and keeps holding when the engine dies or the service
stops, until the user disconnects or turns it off.

## Notes

Decided by the person on 2026-10-20: the kill switch is in v1 on Windows too, and is tested properly
(B-0188).

## Decision, 2026-10-26

The person: q13 the person clicks UAC when asked.

## Plan, 2026-12-06 (read at core v0.2.39, plugin v0.2.41)
What exists: the sing-tun fork's strict route opens a dynamic WFP session per TUN (permits the service and the TUN,
blocks port 53 off the TUN, blocks IPv6 without a TUN address) and dies with the device; no IPv4 block-all; the
`with_tun2socks` variant has none. The core's own WFP code is hand-written on `x/sys/windows` (`hotspot_wfp_windows.go`).
How: write it in the core on `x/sys/windows`, the hotspot's declarations moved into a shared `wfp_windows.go`; port
wireguard-windows' `tunnel/firewall` rule builders (MIT, already in go.mod at v1.1.1) with their MIT header, not import
the package (one LUID, no LAN or address permits, dynamic only). Filters are static (outside a dynamic session, without
the PERSISTENT flag): they live until deleted, BFE stops or the machine shuts down (Microsoft Learn, Object Management).
Filters: one sublayer (fixed provider and sublayer GUIDs, weight 0xFFFF) on ALE connect and recv-accept, IPv4 and IPv6:
15 hard permit the service exe's App ID and LocalSystem; 14 permit the TUN's LUID; 13 loopback; 12 block remote port 53;
11 permit DHCPv4/v6 and NDP; 10 permit LAN only with local networks on (10/8, 172.16/12, 192.168/16, 169.254/16, 224/4,
broadcast, fe80::/10, fc00::/7, ff00::/8; never 100.64/10) and the hotspot's interface while sharing; 0 block all.
Every change is one transaction (delete ours, add the new set, commit): no gap between two sets.
The server gets out because the service process is permitted, not by its address: a server change, a chain, a
balancer or a new B-0460 generation needs no filter change, and a CDN-fronted server's address is not opened to every app.
Trap: under the block the Windows DNS client (Dnscache) cannot resolve a server name on reconnect; the service resolves
the first hop itself (B-0460's bootstrap, or the physical adapter's resolvers queried by the service on that interface).
B-0458 closes with the same rules: IPv6 off the TUN, DNS off the TUN, private ranges only with local networks on.
Lifecycle: arm in `engine_start` before the TUN (a start that cannot arm fails); hold on engine failure, service stop or
crash or update, app crash, sleep, network change; release on `engine_stop` (any id, OK with no engine), a start with
the opt off, a change of Windows user, the uninstaller's clear verb, reboot or BFE stop; a starting service adopts a
standing sublayer.
Reporting: event 601 `OutsideTunnelBlockEvent {on, error}`, replayed by `replaySession`; opts key `blockOutsideTunnel`;
no new C export (release is EngineStop; the plugin's `disconnect()` must call it while the block is on).
Tests: Go on any OS (the filter plan per mix, arm/hold/release over a fake OS layer, opts, smoke for 601); Windows CI
(struct layouts; a real round trip with a harmless filter on 192.0.2.1, never a block-all on CI); VM only (B-0188).
Order: core (shared WFP layer; the block, event, service hooks, clear verb; the service's first-hop lookup; release),
then plugin (event 601, a state stream, `connect(blockOutsideTunnel:)`, release in `disconnect()`), then app (B-0186,
B-0187, the installer's clear verb, B-0188).
Decisions for the person: q121 on the questions page (2026-12-06).
