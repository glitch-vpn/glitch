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

Drawn by a designer (Opus) in 052be6e0 and 9bd72316, with the glyph in 2412939e: K37 (the hotspot card,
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

c221a44a: the network as value rows with ›, one «Wi-Fi network» drawer with Save for all three, and «Share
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

## Card

Goal: On Windows the user turns on a Wi-Fi hotspot in Settings › Connection; its clients go through the tunnel
and the user's routing while the VPN is up, and directly or nowhere (the block switch) while it is down; the
user sets the network's name, password and band, shares it by a QR code, and sees and blocks the devices on it.
Out of scope: Android and other platforms; a DHCP responder of our own (ICS's, repaired, serves); IPv6 for
clients (they get a link-local address only, so nothing leaks); keeping the tunnel's adapter across a server
switch.
Domains:
- vpn, the core (`glitch-vpn/libglitchcore`, elevated: the service, or the app's own process in a debug or
  portable build): the shared connection and the block, driven by the core's own tunnel events, in the order
  phase 4 records; ICS's repair before a start; a per-device block; events for what it did and what failed.
- vpn, the plugin (`glitch-vpn/glitch_vpn_core_plugin`, unelevated): the hotspot through WinRT
  (`NetworkOperatorTetheringManager`: configure, start, stop, clients, the no-connections timeout, the user's
  own configuration saved and put back), the Dart API, and the bridge to the core's sharing in-process and
  over the service's pipe; the fallback of phase 4's step 8 (restart on the other profile) is the plugin's,
  on the core's event.
- vpn, the app (`lib/data/vpn/`): the wrapper the notifiers call; data: the switch, the block (on by
  default), the name, the password and the band, and the blocked devices; app-ui: the frames below;
  platform: the hotspot stops on quit and comes back when the app starts with the switch on; copy: the
  strings.
Contract: the existing mechanism is the core's session lifecycle — the core already knows each tunnel-up,
server switch and tunnel-down, and the one adapter «GlitchVPN» (B-0503) is the identity it shares; the
hotspot adds an elevated sharing state the plugin sets (`{hotspot on|off, blockWhileTunnelDown}`, and the
blocked devices), applied by the core on its own events, and reported as events through the status port as
every other core event is. The plugin's Dart surface is the contract the app builds against: a hotspot
channel beside `vpn_status_channel.dart` (state: off, starting, on, failed with a reason; the clients; the
bands the adapter has) and calls to configure, start, stop and block. Each builder reads phase 4's order and
this contract before its first write.
Design: K37 (the rules), HS1–HS7, HP1, HP2, NS14, NS15, NP36, the rail item in K2 and the switch row in K15;
NS12 and NP35 for the proxy modes, where the switch is unlocked (Decided, 2026-11-17). An ICS repair runs
inside «Starting» (HS4); what a repair does not fix is «Failed» (HS5) with its reason. The pages win.
Copy: every string of the frames above, drafted on the pages; the copywriter's table goes in as drafted
(the person reviews the list later); the passphrase is not called secret.
Runs:
1. Core: sharing (`HNetCfgStartSharing`/`StopSharing`, found at runtime, with the fallback reported), the
   block (forwarding off on the hotspot's interface, re-applied after every Start), ICS's repair (phase 3:
   HomeNet's stale flags, a missing `PreferredPublicInterface`, `SharedAccess` restarted, never while the
   hotspot runs), the per-device block, the events; the service's pipe command; tests per step, and a live
   check by the builder of what runs unelevated. The per-device block is measured first (a WFP filter at
   `IPFORWARD` by the client's address beside ICS's `NatForwardFilter`, which phase 2 could not judge): if it
   does not drop a client's forwarded traffic, report it and build the rest.
   Released; the plugin's pin bumped.
2. Plugin: WinRT lifecycle and configuration (the old branch's calls and checks, `origin/claude/windows-
   hotspot-vpn-tunnel-langmq`, minus its premise of sharing the tunnel's adapter), the timeout, the saved and
   restored configuration, the Dart channel, the bridge to run 1, the example app; released, the app's pin
   bumped.
3. Copy, in parallel with 1–2.
4. App, against the pinned plugin: data and the wrapper, then the screens; `docs/map/vpn.md` gains the
   hotspot's rules (phases 2–4), and `docs/map/platform.md` what quit and start do.
Flows: the person's walk by hand, elevated, with B-0503's: the hotspot on with the VPN off (block on: no
internet; off: direct), connect (the client exits through the VPN and the user's rules), a server switch, an
engine switch, disconnect, a device blocked and unblocked, the switch off (the user's own hotspot settings
and the timeout back), quit and start again. The client's HTTPS failures through ICS seen on this PC with WSL
in mirrored mode (phase 4) are judged first, with WSL's mirrored mode off, before the core is suspected.
Done when: each repository's gate and CI green, released and pinned; the app's analyzer, the areas' tests
and the whole suite at the merge; the goldens of the frames read; the walk passes.
Base: the core at B-0503's release; the plugin at 852df7a; oss at 5f706e97.

## Contract, fixed 2026-11-17

Between the core and the plugin, so that runs 1 and 2 build side by side:
- `PrepareHotspot()` (an export, synchronous, elevated side): repairs ICS when phase 3's stale state is
  there, and only while no hotspot runs; returns 0, or an error code the plugin maps to a failure reason.
- `SetHotspotSharing(json)` (an export; the whole wanted state on each call, idempotent):
  `{"on": bool, "blockWhileTunnelDown": bool, "blockedClients": ["<IPv4>", …]}`. The core finds the
  hotspot's interface itself (ICS's private index after a start) and applies phase 4's order on its own
  tunnel events from then on. `on: false` stops any sharing pair and lifts the block.
- Event 600, `HotspotSharingEvent`: `{"shared": "tunnel" | "wifi" | "none", "blocked": bool, "error": "",
  "restartOn": "" | "tunnel" | "wifi"}`. `restartOn` is phase 4's step 8: the live switch is unavailable,
  and the plugin restarts the hotspot on that connection's profile.
- In service mode both calls go over the service's pipe as the other exports do, and the event comes back
  on the event pipe.
- The hotspot's lifecycle, configuration, clients and timeout stay WinRT calls in the plugin, unelevated.
The plugin's Dart surface for the app: a hotspot channel with the state (off, starting, on, failed with a
reason), the clients (name, MAC, IPv4, blocked), the bands the adapter offers and why it cannot host one;
calls to configure (name, passphrase, band), start, stop, set the block while the tunnel is down, and block
or unblock a client.

## Progress, 2026-11-17

- Copy: 40 keys under `hotspot.*` in six locales (8e1bbeda); `common.save` serves the network drawer.
- Plugin, first round (branch `b0486-hotspot`, dfdddde, c12b381, cb0353d, on 852df7a): the WinRT lifecycle,
  the timeout, the user's configuration saved DPAPI-encrypted under `%LOCALAPPDATA%` and put back on stop,
  `VpnHotspotChannel` with `sharingSink` as the bridge's seam, the example and a wiki page. Live, unelevated,
  three cycles: start in about 0.3 s, the user's configuration and the timeout back after each stop, a
  hotspot left by an exited process adopted by the next one; the PC's Wi-Fi stayed up. Not run live:
  `restartOn`, a real client's name and address, the failure reasons. Not reviewed yet: the review takes
  both rounds together.
- For the app run: the plugin's `HotspotFailureReason` (unsupported, noConnection, wifiOff,
  operationInProgress, startFailed, configureFailed, bandUnsupported, invalidCredentials, unknown) and the
  copy's `hotspot.reason.*` (wifiOff, busy, noAdapter, cannotHost, bandUnavailable, sharingBroken, timedOut)
  do not match: the app maps one onto the other, `noConnection` needs a string, a reason nothing produces
  loses its key, and `sharingBroken` is `PrepareHotspot`'s failure.

## Contract, amended after the core's review, 2026-11-17

- `on: false` on a core that did not turn sharing on itself (a fresh service, after a crash) stops a pair
  whose public side is the «GlitchVPN» adapter or an adapter that no longer exists, and turns forwarding
  back on on the hotspot's interface; a pair on a physical connection is the user's own Mobile hotspot and
  stays.
- Forwarding on the hotspot's interface is on only while ICS's public side is the connection the phase
  wants; anything unknown or refused is forwarding off.
- The plugin sends `SetHotspotSharing` with the whole state as soon as WinRT reports the hotspot on (never
  before the start: a Wi-Fi Direct adapter of a cast could be taken for it), on every change of the state,
  and again after the core comes back (a service restart, a reattach), since a restarted core has lost the
  per-client filters.

The core's review (two reviewers, 2026-11-17) found three ways clients went out the Wi-Fi while the VPN was
up — the hotspot turned on with the tunnel already up, a refused share turning forwarding back on, and a
Windows without the live-switch exports skipping the block and the fallback — and sharing the Wi-Fi before
the tunnel was gone; all went back to the builder.
- When the core cannot find the hotspot's interface or read ICS's pair (event 600 with `shared: "none"` and an
  `error` while the hotspot should be on), the plugin stops the hotspot and reports it failed: a hotspot the
  core cannot block is not left running. `PrepareHotspot` stays synchronous for the plugin; over the service's
  pipe the core runs the repair off the command's lock and the client waits for it (at most two minutes).

## Contract, amended after the core's second review, 2026-11-18

The second security review found that ICS's pair can be written by any local user (`HKLM\SOFTWARE\Microsoft\
Windows\CurrentVersion\SharedAccess` grants Users set-value here, and the `HNetCfgGet*` exports likely read
it), so the core no longer trusts it:
- The hotspot's interface is the one Wi-Fi Direct virtual adapter that is up, identified by its
  `ComponentId` (`{5d624f94-8850-40c3-a3fa-a4fd2080baf3}\vwifimp_wfd`, in the network class key, which Users
  can only read). Two such adapters up (a cast beside the hotspot) is unknown: nothing is shared and
  forwarding is off on both.
- Forwarding is on only while the core's own last successful share holds the wanted public side on that
  adapter; it shares again on every `SetHotspotSharing` and every tunnel-up.
- `on` in `SetHotspotSharing` follows WinRT's operational state: the plugin sends `on: false` as soon as the
  hotspot is off for any cause (stopped from Windows' settings, a failure), so a Wi-Fi Direct adapter of a
  cast is never taken for the hotspot while ours is off.
- A Windows without the live-switch exports cannot confirm a share, so there the core keeps forwarding off
  and reports `shared: "none"` with an error; the plugin stops the hotspot and reports it failed. The
  restart on the other profile (phase 4's step 8) is not used. The exports are on Windows 11 23H2; Windows 10
  and 24H2 are unmeasured.
- `PrepareHotspot` over the pipe carries a token: a finished repair's answer goes to the caller that started
  it.

## Progress, 2026-11-18: the core's run

The core's main at 483298f (on v0.2.26): `PrepareHotspot`, `SetHotspotSharing`, event 600, the service's
pipe commands, the order driven from the controller's own lifecycle events. Three review rounds, two
reviewers each (domain and security), probed over the fake OS with a leak checker and mutations:
- round 1: three ways clients left by the Wi-Fi while the VPN was up, the Wi-Fi shared before the tunnel was
  gone, the repair turning off a working share, the pipe held for a minute;
- round 2: ICS's pair is user-writable, so the core trusted data any local user can forge (a new builder took
  the branch);
- round 3: nothing blocking; the last fixes (the block kept through failed adapter listings, an error after
  10 s without the hotspot's adapter, an off stopping the core's own pair after the adapter went) were read
  by the coordinator, each pinned by a test a mutation fails.
Left as decided: a forged read-back that agrees with a stale record (needs an elevated live move); a share
re-run on every request (the walk measures whether clients notice); two concurrent repair callers dropping
each other's answers. Never run elevated: the sharing calls, forwarding, the repair, the WFP filters; the
adapter's operational state while a hotspot runs; the per-client block's effect.

- Cost: copywriter (Sonnet, medium) 104k tokens, 18 calls, 5 minutes. Plugin's first round, domain-dev
  (Sonnet) 198k, 70 calls, 17 minutes. Core: domain-dev (Sonnet) 626k, 132 calls, 62 minutes over two rounds;
  a second domain-dev (Sonnet, high) 785k, 150 calls, 62 minutes over two rounds; domain-reviewer (Opus,
  xhigh) 1043k, 134 calls, 61 minutes over three rounds, 2 blocking findings in the first; security-reviewer
  (Opus) 529k, 62 calls, 14 minutes over three rounds, 3 critical findings in the first and 1 in the second.

## Contract, amended after the plugin's review, 2026-11-18

- `on` follows WinRT's operational state strictly: `on: false` only once WinRT confirms the hotspot off (a
  stop that turned it off, whatever the restore of the user's settings then did; Windows' own report). A
  reconfigure that restarts the access point within one call never sends `on: false`: once WinRT reports it
  on again the plugin sends the whole state again (`on: true`), and the core shares again on the adapter; a reconfigure Windows refuses before stopping leaves the hotspot on and the state `on: true`. A
  Save that changes nothing changes nothing. A state the core has not taken is retried whatever the hotspot
  is doing, until it is.
- `restartOn` goes from the core's event 600 and from the plugin: a refused share is `shared: "none"` with an
  error, and the plugin stops the hotspot. Nothing restarts it on the tunnel's profile (phase 2: a hotspot
  started from it turns off with the tunnel).
- The core's client reports a reconnect to a restarted service as event 508 (`[service] Reattached`), and the
  plugin sends the whole state again on it, as on `initialize`, a reclaim and every engine «connecting».
- A core that has not taken `on: true` within about ten seconds of the start (three polls) leaves the hotspot
  stopped and failed (`coreUnreachable`).
- A blocked device keeps the IPv4 it was last seen with, and stays in `blockedClients` while it is not listed.
  A device Windows never lists (a static address, phase 2) cannot be blocked by address.
- The capability's reason is a code (no adapter, the adapter cannot host one, no connection to share), not
  text.

## Progress, 2026-11-18: the core and the plugin released

- Core v0.2.27 (d2de7a3): the hotspot's sharing; v0.2.28 (02b4465): `restartOn` gone from event 600, and
  event 508 `[service] Reattached` on every re-subscription of the core's client after the first. On the way,
  CI showed a fd-count test failing after the hotspot's tests changed timing: the test before it left sockets
  and a splice pipe to close late, at f827812 too on two CPUs (fixed in d2de7a3; B-0505 holds the rest).
- Plugin v0.2.29 (3a9af0e, on core v0.2.28): WinRT lifecycle, configuration, clients and timeout, the user's
  settings saved DPAPI-encrypted and put back, `VpnHotspotChannel` with the bridge to the core: `on` follows
  WinRT strictly, the state is resent on `initialize`, a reclaim, every engine «connecting» and event 508, a
  state the core has not taken is retried, a core that never takes `on: true` stops the hotspot after three
  polls, event 600 with `none` and an error stops it, blocked devices keep their last address unless Windows
  leased it on. Two review rounds (one blocking finding in the first: `on: false` sent on every reconfigure
  while the hotspot ran); the last small fixes were read by the coordinator.
- App pin 411d24d1. Live, unelevated: start, stop and the user's settings back, a hotspot left by an exited
  process adopted, and the core's «cannot block» failure stopping the hotspot end to end. Never run elevated.

- Cost: plugin domain-dev (Sonnet) about 406k tokens by its last count, 180 calls, 55 minutes over six
  rounds; plugin domain-reviewer (Opus, xhigh) about 366k by its last count, 92 calls, 30 minutes over two
  rounds, one blocking finding in the first. A core domain-dev (Sonnet, high) for the reattach event and the
  fd test: about 504k by its last count, 53 calls, 36 minutes.

## Run 4, the app, sharpened 2026-11-18

Contract (data + vpn, first): the hotspot's settings persisted — the switch, the block while the VPN is off
(on by default), the name, the passphrase and the band, the blocked devices (MAC and last name); a wrapper in
`lib/data/vpn/` over the plugin's `VpnHotspotChannel` (only `lib/data/vpn/` touches the plugin) with the
state, the devices, the capability and the actions, and the plugin's reasons mapped to the app's own reason
type; providers the screens read; the lifecycle: on start with the switch on, reconcile and start; the switch
off stops; quitting the app stops (`docs/map/platform.md` gains what quit and start do); not on Android.
Copy (beside it): the plugin's reasons onto `hotspot.reason.*` — unsupported → `noAdapter` or `cannotHost` by
its code; `noConnection` → a new `noConnection`; `wifiOff`; `operationInProgress` → `busy`;
`bandUnsupported` → `bandUnavailable`; `sharingFailed` and `sharingRepairFailed` → `sharingBroken`;
`coreUnreachable` and `sharingNeedsElevation` → the app's existing words for the service not answering and for
administrator rights where they exist; start, configure, stop failures and unknown → `state.failed` with no
reason. The capability's codes onto `hotspot.unavailable.*`, with `noConnection`; `unavailable.policy`,
`unavailable.edition` and any reason nothing produces leave.
UI (after both merge): K37, HS1–HS7, HP1, HP2, NS14, NS15, NP36, the rail item in K2, the switch row in K15.
- Decided 2026-11-18 (the coordinator): a hard kill of the app leaves the hotspot running; with the service
  the core's block holds, and with the in-process core ICS is left on the gone tunnel or with forwarding
  off, both closed; the next start adopts the hotspot. The band choice offers only the bands the adapter
  reports.

## Progress, 2026-11-18: the app

On oss at b6a33442: the settings in the database (schema 38: the switch, the block on by default, name,
passphrase, band, the blocked devices), `HotspotService` the only reader of the plugin's channel, the
providers, the lifecycle (started after the core loads with the switch on; quitting stops only a hotspot of
ours, the user's own Mobile hotspot stays), and the screens: K37, HS1–HS7, HP1, HP2, the switch row
(NS14, NS15, NP36), the rail item, the kit's facts row, `GlitchSettingsRow.detail`, `GlitchField`'s
`obscured` and byte limit with F2's counter, `settingsColumnWidth`. 76 goldens, read whole by one reader.
Whole suite 5745 green. Reviews: data/vpn one blocking (quit turned off the user's own hotspot), the UI none
blocking.

For the next design pass: the switch stands alone in a block until B-0030's mode block exists (K37 rejects a
block of one row); the rail's text on the pages still hides the item in the proxy modes; the unavailable
state «No internet connection» has no frame, and «policy» and «edition» left the code; the block limit is
the disabled Block's tooltip; a masked password shows a dot per character while typed. B-0507: the count
holds a blocked device that left.

Waits on: the fixes below, then the person's walk of quitting and of the block of one device (step 8).

## Walk, 2026-11-18: the person, elevated, debug build of 93ef26c6

What held: the hotspot stops when the app quits and comes back when it starts, and the user's own Mobile
hotspot settings come back; the rest works as decided, in the person's words.

What did not:

- Quitting ends in the MSVC debug runtime's «abort() has been called», after «Failed to respond to a
  message. This is a memory leak.» The plugin runs each hotspot call on a detached `std::thread` that
  holds the file-scope `g_mutex` (`windows/hotspot.cpp`) for the length of a WinRT call. A call still in
  flight when the window closes (the warning says one was) is killed by `ExitProcess` while it holds the
  mutex; the plugin DLL's static destructors then destroy that mutex, and the debug STL's
  `_Mtx_destroy_in_situ` aborts on a busy mutex («mutex destroyed while busy», MSVC 14.39
  `crt/src/stl/mutex.cpp:50`). A worker that finishes after the plugin object is gone also writes into
  its freed `done_mutex_` and `done_`, in release as well. Inferred from the dialog, the warning and the
  code; not reproduced here, since a run starts the person's hotspot.
- The screen's content sits in the middle of the body's height. The desktop shell's row lays the body out
  with `CrossAxisAlignment.center`, so a body whose root is a scroll view shrinks to its content and is
  centred; Settings and Info fill the height with a column and do not show it.
- At startup the advanced home's footer overflows (126 and 19 px, `subscriptions_footer.dart:87`): B-0267.
- `accessibility_bridge.cc(114) Failed to update ui::AXTree, error: 1254 will not be in the tree and is
  not the new root`, seven times, on opening the screen and on quitting: B-0508.

- Cost: data/vpn domain-dev (Sonnet) about 249k tokens by its last count, 97 calls, 21 minutes over three
  rounds; its review (Opus, high) 196k, 81 calls, 12 minutes, one blocking; style-reviewer (Sonnet) 108k, 12
  calls, 2 minutes. UI domain-dev (Sonnet) about 517k by its last count, 305 calls, 66 minutes over three
  rounds; its review (Opus, high) 322k, 54 calls, 7 minutes, none blocking; golden reader (Sonnet) 185k, 93
  calls, 3 minutes. Copywriters (Sonnet, medium) 77k and 80k, 61 calls, 6 minutes.

## Second walk, 2026-11-18: the person, elevated, oss a903b569 with plugin v0.2.30

- Blocking a connected device does not work: the phone keeps its internet after Block. Under diagnosis.
- Quitting with the hotspot on takes 5 to 8 seconds, and the window stays on screen the whole time, so
  the click reads as ignored. The wait stays; the window is to go at once.
- No abort at quit was reported.

The per-device block, measured (elevated, phone blocked and loading pages, tunnel up and down): the core's
filter is installed (`netsh wfp show filters`: «Glitch hotspot client block 192.168.137.24»,
`FWPM_LAYER_IPFORWARD_V4`, `IP_SOURCE_ADDRESS`, block) and never fires. A 20 s `netsh wfp capture` held
421 drops, none by that filter and none naming 192.168.137.x, while the phone kept its internet, through
the tunnel with it up and directly with it down. ICS's NAT works at the forwarding layer itself
(`NatForwardFilter`), so a source-address condition there never sees the client's own address. The
address reached the core and the filter went in, so the IPv4 and the install are not the fault. Next: a
throwaway probe tries the MAC frame layer, the inbound IP packet layer and the forwarded replies, one at a
time on the person's machine, before the core's filter moves.

The probe, one filter at a time for 45 s with the tunnel down and the phone pinging: `INBOUND_IPPACKET_V4`
with the phone as the remote address dropped nothing; `IPFORWARD_V4` with the phone as the destination
dropped every ping while it stood and the phone stayed on Wi-Fi; `INBOUND_MAC_FRAME_ETHERNET` by the
phone's MAC cut it off Wi-Fi altogether; the native MAC layer refused the condition. The core now blocks
by destination (libglitchcore 61c88ba, bd8274c). What a blocked device sends that needs no answer still
leaves, and it still reaches the PC's own DNS proxy; blocking those is a decision for later, not this fix.
B-0510: a device given a blocked device's old address.

## Contract, amended after the block was measured, 2026-11-18

- `SetHotspotSharing`'s `blockedClients` carries MAC addresses, `"aa:bb:cc:dd:ee:ff"`, at most eight; an
  IPv4 is refused as a bad request. The core blocks each at `FWPM_LAYER_INBOUND_MAC_FRAME_ETHERNET` with
  `FWPM_CONDITION_MAC_REMOTE_ADDRESS` equal to it, in its dynamic session: every frame the device sends
  is dropped, so it gets nothing through the PC, and Android leaves the network after a while (the
  person, 2026-11-18: «блокировка» means exactly that). The forward-layer filter by address goes.
- The plugin sends the blocked devices' MACs as they are; it keeps no address for a blocked device, and a
  device Windows does not list is blocked all the same.
- Supersedes the IPv4 lines of «Contract, fixed 2026-11-17» and «amended after the plugin's review».

## Released, 2026-11-18: the block by MAC, a clean quit, a connect behind a stop

- Plugin v0.2.30 (abc7132): the app quits while a hotspot call runs (the mutex is never destroyed; a late
  worker drops its result), and a connect waits for a stop in progress to report its end (B-0509).
- Core v0.2.29 (8c7673f) and plugin v0.2.31 (90db87a): the per-device block by MAC on the hotspot's
  adapter, held on the last known adapter while the list fails; the forward-layer filter is gone. Two
  rounds of review; the probe's measurement is the evidence, the core's own filter has not been seen live.
- The app (oss 60603032 and before): the pin, the window hidden first on a quit with the hotspot not off,
  the hotspot screen filling the body, the larger desktop shell drawn only once the window has grown
  (B-0267). Whole suite 5752 green.

Waits on: the person's walk of the MAC block (with the tunnel up and down, and a second client), the quit,
and B-0503's engine switch.

## Done, 2026-11-18

The person's third walk, elevated, on oss 60603032 (core v0.2.29, plugin v0.2.31): the block by MAC cuts
a phone's internet; quitting with the hotspot on takes the window away at once. Earlier walks the same day:
the hotspot stops with the app and comes back with it, the user's own Mobile hotspot settings return, and
the rest works as decided. A blocked phone that tries to join still shows in the device list (B-0507).

Commits: core f827812 … 02b4465, 61c88ba, bd8274c, a27021e, ac530c3, 8c7673f (v0.2.26–v0.2.29); plugin
67f6413 … 3a9af0e, b4a10e1 … abc7132, 70013b8 … 90db87a (v0.2.28–v0.2.31); the app's runs on oss up to
60603032. Left for later: B-0505 to B-0511.

## Cost, 2026-11-18 after the first walk

Diagnosis and fixes: shell and first layout fullstack (Sonnet) 110k tokens, 46 calls, 9 minutes; quit hide
fullstack (Sonnet) 79k, 15 calls, 4 minutes; block diagnosis domain-dev (Sonnet) 108k, 16 calls, 2 minutes;
probe builder domain-dev (Sonnet) 87k, 17 calls, 3 minutes; MAC block domain-dev (Sonnet) about 251k over two
rounds, 38 calls, 12 minutes. Reviews (Opus, high): the plugin's quit fix 106k, 26 calls, 5 minutes, none
blocking; the connect wait 94k, 30 calls, 4 minutes, none blocking; the destination filter 91k, 16 calls, 3
minutes, none blocking; the MAC block 139k, 35 calls, 5 minutes, two should-fix; its re-review 83k, 23 calls,
4 minutes, none blocking.
