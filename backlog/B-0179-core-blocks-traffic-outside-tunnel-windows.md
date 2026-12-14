# B-0179: The core blocks traffic outside the tunnel on Windows

Domain: vpn, platform
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0186, B-0187, B-0188, B-0697, B-0701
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

## Plan revised after the person's review, 2026-12-06
The person sent the first decisions back: a reboot must not open a hole, Disconnect must not open traffic (no internet
without the VPN while the switch is on, as Android's «Block connections without VPN»), the hotspot keeps its own guests'
toggle (K37), and a change applies at once. So:
- The switch is a setting of the whole PC, held by the core in WFP, not an `EngineStart` option: a new export
  `SetTrafficBlock({on, localNetworks})` (a header change, a `set_traffic_block` service command, refused without the
  service), applied at once in both directions; event 601 `TrafficBlockEvent {on, localNetworks[, error]}` after every
  change and at service start, replayed by `replaySession`; capability `trafficBlock`.
- A persistent provider (service name GlitchVpnCore) and sublayer; the persistent set as before (service App ID and
  LocalSystem, TUN LUID, loopback, port 53 blocked, DHCP/NDP, the LAN when allowed and the hotspot's DHCP/DNS to the PC,
  block all) and a boot-time set (loopback, DHCP/NDP, LAN if allowed, block all) from tcpip.sys until BFE, handed over
  atomically (Microsoft Learn, *WFP Operation*); the installer adds `depend= BFE`.
- It holds through Disconnect, Quit, engine or service failure, updates and reboots. Escapes: the app's switch; a
  Start-menu repair item running the service binary as administrator that deletes our objects with no service or
  network; the uninstaller's repair, and BFE skips our persistent filters once the service is gone.
- The first hop is resolved by the service (Dnscache is blocked); the app's own traffic, pings and relays move into the
  service (C4, part of B-0460's Windows step) so they work under the block when encrypted through a server.
- Hotspot guests' traffic is forwarded by ICS and not seen by these filters: their toggle stays the only control.
- Order: core C1 (shared WFP layer), C2 (the block, export, command, event, repair), C3 (first-hop lookup), C4 (own
  traffic in the service), a release; plugin; installer; app (B-0186, B-0187, B-0188 on a VM).
- The person's remaining decisions: q121 on the questions page (eight situations, 2026-12-06).

## Decided by the person, 2026-12-06 (q121)
All eight recommendations accepted, with these additions:
- 4 (the app's own traffic while disconnected under the block): when the user asked for it (a refresh, a check), a
  toast says the kill switch holds it; when it was automatic, it waits silently.
- 5 (the escape path): the app tells the user about the Start-menu item at the moment they turn the switch on.
- 6 (hotspot guests' name lookups): as recommended.
- 7 (captive portals): if a sign-in page of a public Wi-Fi can be detected while the switch holds, a toast that does
  not hide by itself says to turn the kill switch off to sign in, with an action that opens the setting focused. Open
  for the plan: Windows' own detection (NCSI) is blocked by the switch, so detection may need a probe from the service
  outside the tunnel — new traffic under AGENTS.md's hard rules, to be put to the person before it is built.


## Decision, 2026-12-10 (q169)
The block also covers traffic Windows forwards for WSL2, Docker Desktop and Hyper-V's virtual machines through NAT:
the ALE filters see only the PC's own connections, so with the switch on and the VPN off that traffic left outside the
tunnel. Close it in this card, before the release: filters at the IP-forward layers, in the same provider and sublayer,
persistent and boot-time, that let forwarded traffic out only through the tunnel, to the LAN when local networks are
allowed, and for hotspot guests as their toggle (K37) says. The person, as a WSL user, expects the switch to keep it in;
the extra core round is fine because nothing is released before the walk proves it.
Weighed: right; the turn-on dialog (NS25) promises that apps reach the internet only through the VPN, and to the user
WSL, Docker and virtual machines are apps on the PC; the people this client draws are the ones most likely to run
them. wireguard-windows filters the same ALE layers and leaves this gap, so it is not common practice, but it is a
hole in what this switch promises. What it changes: a core round after the fourth, and a walk in B-0697's machine with
nested virtualization and WSL2 inside it, measuring forwarded traffic before and after; WSL2's mirrored networking
uses the PC's own stack and is covered by the ALE filters already.

## Walk, 2026-12-10 (core 103b6e4, B-0697's machine)
The service built from `103b6e4` with mingw, installed as the installer does today (`start= auto`, LocalSystem), in a
Windows 11 Enterprise evaluation machine; requests sent as the app's DLL sends them, from a probe test.
- The elevated WFP test (`-tags wfpblock`) passes and leaves nothing behind.
- After `sc sidtype unrestricted` with no restart, a turn-on answers 5 («the service needs a restart») and installs
  nothing; after a restart, 0: no TCP, no DNS, no HTTP, the gateway silent, 46 filters (23 persistent, 23 boot-time).
- The block holds while the service is stopped, after it starts again, and after a reboot (17 s and a minute after
  boot).
- From the console user unelevated (medium integrity, Administrators deny-only), turning local networks on answers 0
  and the gateway answers while the internet stays blocked: the pipe admits the served user.
- A request with no `on` (`{"localNetworks":false}`) removed the block: the fourth round's finding 4.
- With the service set to manual start, after a reboot all 23 persistent filters were `FWPM_FILTER_FLAG_DISABLED`, the
  service stopped and the internet open: the fourth round's finding 1.

## Walk, 2026-12-10, later (cores c6717b8 to 75ff307, B-0697's machine with WSL 2 inside)
- `c6717b8` ended the service on every turn-on: `queryServiceStartsAutomatically` cast a 4-byte-aligned byte buffer to
  `QUERY_SERVICE_CONFIG`, and `QueryServiceConfigW` faulted reading it (fixed in round 6, with a test against BFE).
- At `75ff307`: a turn-on blocks the PC (102 filters), `repair` clears it, a 15 s keep holds 13 s and is gone by 17 s,
  a reboot inside the wait falls back, a kept block holds across a reboot; the race tests pass.
- Forwarded traffic is not held: with the block on, WSL (NAT networking) still reaches 1.1.1.1 by IP; only its DNS
  fails. WinNAT/HNS traffic passes the ALE, IP-forward, IP-packet, transport and vSwitch layers unseen.
- A spike measured what holds it: `FWPM_LAYER_INBOUND_MAC_FRAME_ETHERNET` on adapters without IF_CONNECTOR_PRESENT
  (also WSL's `firewall=false` network), but with no IP fields it cuts WSL ↔ Windows and WSL → LAN; Hyper-V firewall for
  WSL holds by IP but a user's `.wslconfig` turns it off and it must be opened while the tunnel is up.

## Decision, 2026-12-10 (q177, q178)
WSL, Docker and virtual machines are held by a parked tunnel: while the switch is on, a Wintun adapter stays with the
routes 0/1, 128/1, ::/1 and 8000::/1, the tunnel while connected and a sink that drops what reaches it while the VPN is
off; WinNAT follows the PC's routes, so forwarded traffic goes into it, while the narrower routes of WSL's network and
the LAN keep WSL ↔ Windows and the LAN working. At boot and on a service crash, when the adapter is gone, a persistent
and boot-time block on the MAC-frame layer holds the virtual adapters, with permits for an External switch's host vNIC
and the hotspot, and a permit the running service holds. The IP-forward filters go. The person first chose the hybrid
of Hyper-V firewall and the MAC layer (q177, d), asked for a second opinion (Gemini 4 Neon, extra high, in Cursor), and
took the parked tunnel instead (q178).
Weighed: right; of the measured options it is the only one that holds WSL through a tunnel drop or a reconnect — the
case the switch exists for — where the hybrid would leak until the firewall was flipped back; it covers Docker and
Default Switch machines the Hyper-V firewall does not, keeps WSL ↔ Windows and the LAN, and fails closed at boot and on
a crash. Route-based holding is how earlier VPN clients kept forwarded traffic in. What it changes: the core's tunnel
life cycle (the riskiest path, so a plan from the code first), the service's own sockets bound to the physical
interface, a walk with a real server in the machine. Known gaps, for a later card: routes more specific than /1 that a
DHCP server pushes (option 121), and WSL's mirrored networking.

## Decision, 2026-12-10 (q179)
While the switch is on, hotspot guests also go out only through the VPN: their traffic is forwarded like WSL's and
falls into the «Glitch Kill Switch» sink while the VPN is off. The hotspot's «direct» choice (K37) shows unavailable,
with the reason, while the switch is on. The private ranges stay out of the sink (K15), for WSL too.
Weighed: right; one rule for everything that leaves the PC is what the turn-on dialog promises (NS25), and Windows
offers no simple per-adapter route that would let guests out past the sink. What it changes: K37 gets a drawn state
and a string; the app greys the choice from the switch's state (B-0187); nothing more in the core.

The walk runs in the Windows virtual machine of B-0697, never on the host.

## Done

Released in libglitchcore v0.2.45 (14 Dec 2026), built against the sing-tun fork's v0.4.30-glitch.1, and consumed by
the plugin's v0.2.49; walked through the app in the walk machine with B-0187 (see its `## Done`). B-0458 stays open on
its own.
