# B-0486: Windows shares the VPN over a Wi-Fi hotspot

Domain: platform, vpn, app-ui, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-11-16, the person (on the roadmap, never filed)
Related: B-0030, B-0469

## What happens

There is no way to let a device that has no VPN client, such as a TV or a console, go through Glitch VPN by
joining the laptop's Wi-Fi.

## What should happen

On Windows, the app starts a Wi-Fi hotspot whose clients' traffic goes through the tunnel and through the
user's routing. The user sees the network's name and password, can change them, and sees who is
connected. It needs administrator rights, as the tunnel does.

## Notes

The plugin has an unmerged branch, `origin/claude/windows-hotspot-vpn-tunnel-langmq` (named in B-0078), with
an earlier attempt: read it first and take what still holds. The person, 2026-11-16: in v1, in M11.

## Design direction, 2026-11-16 (the person)

A switch in the settings turns the hotspot on. With it on, a Wi-Fi screen appears, where the user sets
the network's name and password and manages the connected clients. The designer draws it after the
proxy modes' redraw (B-0030), since both touch Settings › Connection. The screen is a navigation item
beside Home, Info and Settings, shown while the hotspot is on (the person, 2026-11-16).

## What the drawing assumes, 2026-11-16 (the coordinator, for the person's review)

Hotspot clients never get traffic outside the tunnel: the hotspot runs only while the VPN is connected
in VPN mode, starting and stopping with the connection, and the switch is unavailable in the proxy modes.
Windows Mobile Hotspot cannot disconnect a device, so blocking one is ours: its traffic is dropped, it
stays listed as blocked, and the block list is kept. At most eight devices, a WPA2 password of at least
eight characters, and a band of Auto, 2.4 GHz or 5 GHz where the adapter has it.

## Design, 2026-11-16

Drawn by a designer (Opus) in dce1c789 and 1c44f1c7, with the glyph in d213966f: K37 (the hotspot card,
with its rules and the rejected options in Russian), flow H (HS1–HS5, HP1), NS14, NS15 and NP36, the
rail's hotspot item in K2 and the switch row in K15; NS12 and NP35 show the switch locked in the proxy
modes. The switch is the last row of the connection mode block; the rail item shows while it is on in VPN
mode; the screen is a settings page with the state row, name, password and band, then the devices with
«Block» and «Unblock». Strings are drafts. The person reviews the frames.

## The person's review, 2026-11-16

- HS1: the name and password fields lie open down the screen again. The screen keeps them, but as the
  proxy's settings do: rows with their values, and a drawer that slides out to change them.
- A QR code to join the network is missing. It slides out in a drawer from a button named like «Share
  Wi-Fi», with the network's name and password below it, each copyable there.

## Redrawn after the review, 2026-11-16

0611b6ec: the network as value rows with ›, one «Wi-Fi network» drawer with Save for all three, and «Share
Wi-Fi» as the screen's primary at the end of the state row, opening a drawer with the QR code and the
copyable name and password (HS1–HS7, HP1, HP2).

## The person's second review, 2026-11-16

- The primary «Share Wi-Fi» is too loud on this screen: a secondary is enough.
- The network's settings read as one block, not three rows with three arrows that open the same drawer.

## Decided, 2026-11-16 (the person): the hotspot outlives the tunnel

The hotspot does not stop with the tunnel: a server switch drops the connection for a moment, and a Wi-Fi
that went off with it would have to be started again from the settings. It runs while its switch is on,
whatever the tunnel does. A switch, «block the network while the VPN is off», decides what its clients get
while the tunnel is down: on, they keep the Wi-Fi and have no internet (their traffic goes nowhere); off,
they go out directly, without the VPN. While the tunnel is up their traffic goes through it, as before.
This replaces «What the drawing assumes» above, where the hotspot ran only while the VPN was connected.
Proposed with it, for the person's review of the frames: the block is on by default, and the hotspot's
switch is no longer locked in the proxy modes, since there the tunnel is simply always down.

## Decided, 2026-11-17

The person: the block while the VPN is off is on by default, and the hotspot's switch is unlocked in the
proxy modes.

## Spike, phase 1, 2026-11-17

Unelevated, through WinRT: the hotspot is configured, started and stopped without administrator rights;
the PC stays on its own Wi-Fi meanwhile (station on channel 36, access point on 149); the hotspot outlives
the process that started it; the shared connection is chosen by the profile handed to the manager; at most
8 clients; no WPA3 and no session-only configuration on Windows 11 23H2, so ours overwrites the system's
Mobile hotspot settings. Only WFP needs an administrator. The plugin's old branch shared the tunnel's
adapter, which sing-tun deletes on every disconnect and server switch: its premise does not hold; its
WinRT calls and the SSID and passphrase checks do.

On this machine the hotspot's clients get no address: ICS's DHCP serves only Hyper-V's Default Switch
(172.26.128.1) and never binds 192.168.137.1, likely for Windows' own Mobile hotspot too. The person:
solve it in the product rather than leave it to the machine. Proposed: after a start, check that DHCP
serves the hotspot's address, and if not, restart ICS (`SharedAccess`) or enable sharing on the pair of
connections through `INetSharingManager`, from the elevated service; a DHCP responder of our own in the
service only if that fails on some machines; and the app says when clients get no address. A third spike
run tests the restart.

## Spike, phase 2, 2026-11-17

Elevated, with the phone as the client (a static address for the DHCP gap). Settled:
- the hotspot shares the PC's own physical connection, never the tunnel's adapter: shared from the
  tunnel's, it turned off within a second of a disconnect; shared from the Wi-Fi's, it stayed on through
  connect, disconnect and reconnect;
- the block while the VPN is off is forwarding turned off on the hotspot's interface: clients keep the
  Wi-Fi and reach the PC, nothing beyond it; ICS turns forwarding on at every start, so the owner applies
  it again after each; it needs an administrator, so it is the `GlitchVpnCore` service's (the
  in-process core in a debug build); the plugin, unelevated, owns the hotspot's lifecycle, configuration
  and clients;
- a WFP block at `IPFORWARD` competes with ICS's own `NatForwardFilter` callout there and could not be
  judged.
Not measurable on this PC: ICS forwards nothing for a client here (no DHCP on the hotspot, no public side
— Hyper-V's Default Switch holds it), so whether a client's traffic goes through the tunnel or leaks out
through the Wi-Fi while the tunnel is up is unknown. That is the open risk; it needs a PC where Windows'
own Mobile hotspot gives a client internet. `GetTetheringClients` listed 0 for the statically addressed
phone: the list is likely ICS's leases.

Open product questions: turning off Windows' no-connections timeout while the switch is on; putting back
the user's own Mobile hotspot settings (23H2 has no per-session configuration); what the hotspot does on
quit and after a reboot; the device list without ICS's leases; saying so when ICS is broken; the
passphrase is not secret (Windows stores it readable to any local user).

The draft rules for `docs/map/vpn.md` wait until the tunnel path is measured. Evidence and scripts:
the spike's scratch folder (`B-0486-spike`).

- Cost: general-purpose (Opus), about 540k tokens over three rounds.

## Decided after the spike, 2026-11-17 (the person)

1. While the hotspot's switch is on, the app turns off Windows' no-connections timeout, and puts it back
   when the switch goes off.
2. The user's own Mobile hotspot settings are put back when the switch goes off.
3. The hotspot stops when the app quits, and comes up again after a reboot when the switch is on.
4. Repair, do not only report: users with WSL and Docker Desktop are much the same people as those who
   want a hotspot with a VPN. The person had once shared the VPN's adapter by hand in the adapter's
   «Sharing» tab; the phase 1 probe found ICS's `PreferredPublicInterface` naming an adapter that no
   longer exists, which may be why the hotspot had no public side here. A third spike run resets ICS
   (sharing off on every connection through `INetSharingManager`, the stale preference cleared,
   `SharedAccess` restarted) with Docker running, measures DHCP and a client's internet, and then the
   tunnel path and the block; the reset becomes the service's repair before a start.
5. The interface does not call the hotspot's passphrase secret.

## Spike, phase 3: ICS repaired, and the leak, 2026-11-17

- The stale state: ICS's HomeNet store (`root\Microsoft\HomeNet`, `HNet_ConnectionProperties`) marked a
  «GlitchVPN» adapter that no longer exists as ICS's public side (169 connections recorded, 152 of them old
  «GlitchVPN» adapters). Repair, elevated, with the hotspot off: clear IsIcsPublic/IsIcsPrivate on the
  flagged rows and `Put()` each at its WMI path (CIM cannot resolve them), turn sharing off through
  `INetSharingManager`, drop `PreferredPublicInterface` only when it names a missing adapter, restart
  `SharedAccess` (judge by its new process id). Then, with Docker Desktop running, ICS's DHCP served
  192.168.137.1, the phone got 192.168.137.33, `GetTetheringClients` listed it, and it had the internet
  with the tunnel down. Never restart `SharedAccess` while the hotspot runs: it turns it off.
- **The leak.** Shared from the Wi-Fi's profile, hotspot clients go around the tunnel while it is up: ICS's
  NAT sends their traffic straight out the Wi-Fi with the home address, whatever the PC's routes say; the
  user's rules do not reach them; names resolve through ICS's DNS proxy to the tunnel's FakeIP addresses,
  which then fail. The shared connection decides where clients go.
- The block (forwarding off on the hotspot's interface) held with the tunnel down; it covers IPv4 only,
  and ICS's DNS proxy keeps answering during it.
- The PC's own Wi-Fi dropped at 15:52:36, after WSL's mirrored networking re-plumbed the Wi-Fi's port when
  the tunnel went down, with the 2.4 GHz hotspot beside the station: most likely a driver failure with the
  station and the access point together (inferred). The person had to turn Wi-Fi off and on.
- The helper's elevated restore never ran (its process ended after «stopping»); the coordinator's agent
  restored unelevated what it could: the stored hotspot configuration, the timeout, the app; HomeNet's
  flags stay cleared, which is the repaired state.

- Cost: general-purpose (Opus), about 600k tokens over four runs.

## Spike, phase 4: switching the shared connection live, 2026-11-17

With WSL (mirrored) and Docker running, the PC's own Wi-Fi did not drop across six connects and
disconnects.
- The Mobile hotspot keeps its ICS pair only in icssvc's `PublicIndex`/`PrivateIndex`; `INetSharingManager`
  and HomeNet see nothing of it, and `EnableSharing` on the tunnel fails (0x80040201).
- Restarting the hotspot on the tunnel's profile works: the access point is down about 8 s, then the client
  goes through the tunnel; the phone moved to its saved home network and did not come back by itself.
- The live switch works through `HNetCfgClient.dll`'s undocumented exports `HNetCfgStartSharing(public
  ifIndex, private ifIndex)`, `HNetCfgStopSharing`, `HNetCfgGetPublicIndex`, `HNetCfgGetPrivateIndex`
  (argument order read off the disassembly on 10.0.22631; Get works unelevated, Start was run elevated):
  the hotspot stayed on, the phone kept its association and its lease, each switch cost at most one
  per-second probe, over three cycles.
- With the VPN up and ICS on the tunnel: the client exits through the VPN, the user's rules apply (a RU
  host direct, an ad host blocked), and names resolve to FakeIP through ICS's DNS proxy and connect through
  the tunnel. Many HTTPS destinations from the client did not complete a handshake while the PC reached
  them, with the VPN off as well (1.1.1.1 among them): unexplained, and to be judged on a PC without WSL in
  mirrored mode before the core is suspected.
- If the tunnel goes while ICS points at it, clients keep the Wi-Fi with no internet (closed, no leak); the
  adapter came back with the same GUID and ifIndex, and ICS resumed by itself about 2 s later.
- The block: forwarding off on the hotspot's interface, at once; every `HNetCfgStartSharing` call turns
  forwarding on again, so the block is applied after each. IPv6: clients get only a link-local address in
  every state, so it neither leaks nor works.
- The 5 GHz hotspot failed to start (`WiFiDeviceOff`) beside a 5 GHz station; 2.4 GHz started. ICS's DHCP
  bound 192.168.137.1 4–20 s after a start.

The order for the service (elevated; the app process in a portable build):
1. Start the hotspot from the physical Wi-Fi's profile (WinRT); if the VPN is up, share the tunnel at
   once with `HNetCfgStartSharing(tunnel, hotspot)`.
2. On connect: forwarding off on the hotspot while the tunnel comes up (no leak window), then share the
   tunnel (which turns forwarding on).
3. After every tunnel-up (a server switch, a reconnect), share the tunnel again in case the ifIndex moved.
4. On disconnect with the block off: tear the tunnel down, then share the Wi-Fi (about 1 s closed).
5. On disconnect with the block on: leave the pair on the tunnel and turn forwarding off.
6. After any Start call while the block is on, turn forwarding off again.
7. On hotspot stop, `HNetCfgStopSharing` any pair left.
8. The exports are undocumented: check for them, and fall back to restarting the hotspot on the other
   profile (about 8 s). Windows 10 and 24H2 untested.

- Cost: general-purpose (Opus), about 383k tokens, 181 calls, 76 minutes.
