# B-0678: The tunnel stays dead for minutes after the phone changes networks

Domain: vpn, platform
Kind: defect
Weight: blocks a release
Found: 2026-12-07, the person (outside Russia, xray VLESS over gRPC: the connection drops after a while, seemingly after
switching between Wi-Fi and mobile data); investigated the same day
Related: B-0615, B-0616, B-0516, B-0460

## What happens
Nothing reacts to a change of the default network while connected:
- the plugin's `GlitchVpnService.kt` has no `NetworkCallback` and no `setUnderlyingNetworks` (no `CHANGE_NETWORK_STATE`
  in its manifest); the core runs no interface monitor on Android (mihomo starts with AutoDetectInterface off,
  `mihomoconfig.go` ~856-862); the app has no connectivity listener. The engine's sockets keep the network they were
  opened on;
- xray reuses its cached gRPC ClientConn while it is not Shutdown (`transport/internet/grpc/dial.go` ~88) and the core
  sets no gRPC keepalive (`xrayconfig.go` ~331-334), so a socket that died silently is noticed only by TCP: about 100 s
  with `tcp_retries2` 8 (the test phone), about 15 min with 15, 180 s when idle. mihomo's gun transport is the same
  (no `ping-interval`, one pooled HTTP/2 connection);
- when the core's liveness calls the link down (`linkUp:false`, `liveness.go` ~399-416) it only reports; the app's
  `linkLostProvider` only draws «Reconnecting», and `link_lost.dart` ~11-12 says the core brings the link back, which is
  untrue.
A make-before-break switch (mobile data → Wi-Fi) or a Wi-Fi whose path dies leaves the old socket silent and the tunnel
dead; a break-before-make switch (Wi-Fi drops) destroys the sockets and recovers in seconds, which is why B-0616's walks
with Wi-Fi cuts recovered.

## What should happen
The tunnel moves to the new network within a couple of seconds of a change, and comes back on its own within about
10–15 s whenever the core's liveness calls the link down, on every engine.

## Proposal (from the investigation)
1. Core: an export that resets the engine's server connections (xray: always wrap the system dialer — the own-traffic
   wrapper exists, `internal/xraydialer/managed.go` — track its sockets and close them, gRPC then redials on the current
   network; mihomo: close its connections and rebuild the transports, or re-apply the config in place; fallback: an
   in-place restart keeping the TUN and the session, as v2rayNG does), carried over IPC for the Windows service; the
   liveness probes at once after a reset.
2. Core: when the link reads down, reset once, then retry with a backoff (10 s, 30 s, 60 s, up to the idle interval).
3. Plugin, Android: a `NetworkCallback` while a tunnel is held; `setUnderlyingNetworks` on each change (it also fixes the
   VPN reading metered on Wi-Fi, `platform.md`); about 1 s after the default network changes, call the core's reset.
4. Optional: `tcpUserTimeout` 30–45 s on server sockets. Not gRPC keepalive below 5 min: stock xray servers answer it
   with GOAWAY `too_many_pings`.
5. Docs and copy: `link_lost.dart`'s comment, a paragraph in `docs/map/vpn.md`, `platform.md`.
6. Desktop: the same reset from a monitor in the core (a later card).
How others do it: sing-box closes every connection and its gRPC transport on an interface change
(`route/network.go` ~454-521); v2rayNG fixed this exact failure (PR #5977, 2026-08-01) by reloading the core 1 s after
the upstream changes.

## How to see it
On a phone with a SIM: connect on xray VLESS gRPC on mobile data, turn Wi-Fi on; the per-second `Generic: Stats` lines
show `rx` frozen and `linkUp:false` until TCP gives up. The test phone has no SIM: use the emulator (cellular and Wi-Fi)
or the person's phone; a deterministic core test is a loopback VLESS gRPC server behind a relay that silently freezes an
existing connection while it accepts new ones.

## Evidence
The person's log (rx frozen at 27160578 for every second, tx creeping, DoH through the tunnel timing out, `linkUp:false`,
xray's per-flow `grpc: creating connection` with no dial error); the investigation's report (session scratchpad
`netswitch/`, with v2rayNG's and SFA's monitors in `ext/`).

2026-12-07, the person's answers: reconnecting by hand brings it back at once; it breaks both when Wi-Fi drops and when
it comes back; it did not recover by itself within 3–4 minutes.

## Notes
«Connecting lags», the person's other symptom, needs a log of a connect: not explained here. Questions for the person:
does toggling the VPN fix it at once; does it happen on entering Wi-Fi, on leaving it, or both; does it come back by
itself within 2–15 min.

The person's second answer does not fit the investigation's account of break-before-make: on their phone the tunnel
also dies when Wi-Fi drops and mobile data takes over, where the B-0616 walks (a phone with no SIM, Wi-Fi cut and back)
recovered in seconds. The fix below covers both directions; the builder reproduces both on the emulator before and
after, and says which part each direction needed.

## Card
Goal: on Android the tunnel moves to the new network within about 2 s of a change of the default network, in either
direction (Wi-Fi to mobile data and back), and on every platform it comes back on its own within about 15 s whenever the
core's liveness calls the link down, on xray and mihomo alike.
Out of scope: a network monitor in the core for Windows, Linux and macOS (a later card, proposal item 6); gRPC keepalive
and `tcpUserTimeout` (the liveness-driven reset covers a socket that died silently); «connecting lags», which waits on
a connect log from the person.
Domains: core (`libglitchcore`) — an export that resets the engine's server connections, and the liveness that calls it
when the link reads down, with a backoff; plugin (`glitch_vpn_core_plugin`) — Android's `GlitchVpnService` registers a
default-network callback while it holds a tunnel, calls `setUnderlyingNetworks` on each change, and about 1 s after the
default network changes calls the reset through its JNI bridge (the one `nativeEngineTraffic` uses); app — the
`link_lost.dart` comment, `docs/map/vpn.md` (*Reattach, and what the core owns*) and `docs/map/platform.md` (the VPN no
longer reads metered on Wi-Fi), and the pin.
Contract: one mechanism, the dialers the core already owns for server sockets on both engines (xray's managed dialer in
`internal/xraydialer`, mihomo's socket hook): the reset closes every server socket they hold, so gRPC, HTTP/2 and QUIC
transports redial on the current network. No engine restart, unless a test shows a transport that does not recover
when its socket closes; then an in-place restart that keeps the TUN and the session, named in the report. The export
takes no arguments and returns nothing; the liveness probes again at once after a reset. The backoff when the link stays
down: reset at once, then after 10 s, 30 s and 60 s, then at the liveness idle interval; the link coming back clears it.
No IPC method for the Windows service until a desktop caller exists (the core's own liveness reset runs inside the
service without one).
Design: none.
Copy: none.
Flows: AF sections the core's liveness and Android's tunnel touch, from `dart run tool/areas.dart --files` on the app's
changed paths; a walk on the emulator `Pixel_8_API_33` (cellular and Wi-Fi) with xray VLESS gRPC and with mihomo:
connected on mobile data, Wi-Fi on, then Wi-Fi off, each time traffic within about 2 s (the per-second `Generic: Stats`
line's `rx` moving).
Done when: core — a deterministic test, a loopback VLESS gRPC server behind a relay that freezes an existing connection
silently while it accepts new ones: without the reset traffic stays dead, after it traffic flows on a new connection, on
both engines; a liveness test of the reset and its backoff schedule; the core's gate (all tag sets, race with `-p 2`,
cgo vets, gofmt) and two reviewers. Plugin — its own gate and CI, the service's callback unregistered when the tunnel
stops. App — `flutter analyze` clean, areas `--check` and the named tests, the emulator walk above.
Base: core main after B-0669's release; plugin main after its B-0669 bump; app oss at the pin of that plugin.

2026-12-07, the person asked whether the emulator reproduces it without the fix: nobody had checked. Expected:
mobile data → Wi-Fi should reproduce there — the tunnel's socket stays on the cellular network, which Android keeps up
as a background network once Wi-Fi is the default, and app traffic on a background network is blocked, so the socket
stays open while its packets vanish (the person's log: rx frozen, `grpc: creating connection` with no dial error). That
is Android's own logic, not the radio's. Walking out of Wi-Fi probably does not: on the emulator `svc wifi disable`
removes the interface's address and its sockets fail at once, while in the field Wi-Fi degrades first, the default
moves to cellular, and the socket on the still-connected, dead Wi-Fi dies silently. That direction is checked on the
person's phone. The emulator is first walked on the current build, without the fix, before the walk counts as a check.

2026-12-07, walked on the emulator (`Pixel_8_API_33`, oss 71287cff5, no fix; xray VLESS gRPC server on the host):
neither direction reproduced. Mobile data → Wi-Fi: cellular stayed up as a background network, and the old gRPC
socket failed loudly on its first write (`connection reset by peer`), then xray redialled within about 2 s; idle, the
core's own liveness probe hit the same reset 15 s after the switch and traffic was back about 3 s later. Wi-Fi →
mobile data: redialled in about 0.1 s. The emulator's two networks are one NAT and nothing degrades, so it resets where
the person's phone went silent (rx frozen, no dial error): it cannot check this card. The fix's proof is the core's
frozen-relay test, which shows a silent stall recovering after the reset, and a walk on a phone with a SIM. What does
not depend on the trigger: the person's log already read `linkUp:false`, so the liveness-driven reset alone would have
brought the tunnel back.

2026-12-07, the core's build: on mihomo the card's socket hook could not be used — mihomo v1.19.34's hook gets a
borrowed descriptor before the Go connection that owns it exists, and closing it there would bypass Go's poller. The
coordinator chose mihomo's own config path instead, which the core already uses: parse the session's config again, close
the old adapters (their pooled gRPC, HTTP/2 and QUIC transports go with them) and the server flows mihomo tracks, and
apply it with `force` false, which keeps the TUN listener and the session. Recovery is proven on gRPC on both engines;
QUIC transports (hysteria2, TUIC, xhttp over h3) have no test of their own.

2026-12-07, the core's review: the reset schedule clears only once the link has stayed up for 60 s, not at the first
reading of «up» — a server that answers one probe and stalls again would otherwise be reset every 16–17 s for ever;
a fall back to down within those 60 s continues the schedule where it was. The mihomo reset closes only flows whose leaf
outbound is a server (anything but Direct, Reject, Pass, Compatible or DNS), so direct and LAN traffic stays up while a
server is down; teardown still closes every flow.


2026-12-07, the plugin and the pin: plugin v0.2.44 (`dc79f83`) follows the default network; built in Cursor (Grok),
reviewed by Claude and Gemini, who found the revoke racing the main thread (Android calls `onRevoke` on a binder
thread), a stale report reaching the next tunnel, and a pending reset surviving a second start; fixed in `616bffc` and
`dc79f83`, both rechecked APPROVE. The app pins it at `39a954e0f`, the domain notes at `603a0c875`.

2026-12-07, the person's walk on a Pixel 9 (Android 17, debug build of `603a0c875`): the tunnel came back by itself
on both transports. XHTTP: rx stood still for about 3 s, the old connection ended with `connection reset by peer`,
new dials followed and rx moved again about 3–4 s after the break; `linkUp` stayed true throughout. gRPC: «slower»
by the person's account; the pasted log ends at the break (`software caused connection abort` on every stream at
16:53:33), so the recovery time is not measured yet. Suspected: xray keeps one gRPC `ClientConn` per server and
reconnects it with its own backoff (0.5 s × 1.5 up to 19 s, `transport/internet/grpc/dial.go`), which the dials that
fail during the switch grow and the core's reset does not clear; to be confirmed from the log after the break.

2026-12-07, the cause of the slow gRPC return, found on the Pixel 9: plugin v0.2.44's `registerDefaultNetworkCallback`
was satisfied by the VPN network itself (`dumpsys connectivity`: the app's TRACK_DEFAULT request under network 172,
`tun0`, though the VPN's UID ranges left the app's UID out), so the service never saw Wi-Fi or LTE change and set the
VPN as its own underlying network (`underlying{[172]}`). Wi-Fi → LTE recovered anyway, since Android aborts the sockets
of a network that goes away (Android's log: Wi-Fi lost 17:33:02.37, traffic back by 17:33:04); LTE → Wi-Fi left the gRPC
connection silent on the still-connected LTE (Wi-Fi joined 17:33:14.30, rx frozen 17:33:15–30) until the core's
liveness reset it 15 s later. The backoff suspected above was not it: after each reset gRPC redialled within a second.
The fix (plugin `8375fbe`): the best network that is not a VPN (`registerBestMatchingNetworkCallback` from Android 12,
`requestNetwork` on 9–11 with `CHANGE_NETWORK_STATE`). Walked on the same phone with a trial build (the app at oss and
the plugin at `8375fbe` through a path override): the request reads LISTEN_FOR_BEST under Wi-Fi, the VPN's underlying
network follows Wi-Fi (178, then 180 after Wi-Fi came back), and a per-second HTTP check through the tunnel lost one
request at Wi-Fi off (18:09:50) and one at Wi-Fi on (18:10:19). The person confirmed it on the phone.

## Done
Core: libglitchcore v0.2.43 (`f0d718a`) — the reset of the engine's server connections (xray: the managed dialer's
sockets; mihomo: the session's config parsed again and applied in place, server flows closed) and the liveness that
calls it when the link reads down, at once and after 10 s, 30 s and 60 s, cleared after 60 s up; a JNI export for the
same reset. Plugin: v0.2.44 (`dc79f83`) and v0.2.45 (`c29c214`) — the service follows the best network that is not a
VPN while it holds a tunnel, names it as the VPN's underlying network, and resets about 1 s after it changes. App: pins
at `39a954e0f` and `f7d95e275`, the domain notes at `603a0c875` and `5056b9b2c`, the phone skill's checks at
`5056b9b2c`. Walked on the person's Pixel 9: a return to Wi-Fi from mobile data costs one request, Wi-Fi to mobile data
one; the person confirmed it.
Known limits, not built: QUIC transports (hysteria2, TUIC, xhttp over h3) have no recovery test of their own; Android
7–8.1 keep `registerDefaultNetworkCallback`, inferred to name the network beneath there and not walked; a work profile's
or an OEM's per-app network preference could route the app over a network the request does not follow (Android 12+);
after a request the system cannot keep (Android 9–11, `onUnavailable`) the last underlying network stays set for the
session; desktop has no network monitor (proposal item 6). The log saying when the network changed and when a reset
ran is B-0682.

## Cost
Core: three rounds in Codex (GPT-6.2 Sol) and three in Cursor, six review rounds by Claude (Claude Code) and Gemini
(agy), the coordinator's gate twice. Plugin: one round in Cursor (Grok 4.7), the coordinator's fixes for two review
rounds and for the cause the phone walk found; Claude and Gemini reviewed and rechecked each. App: the coordinator.
Walks: the emulator (did not reproduce), then the person's Pixel 9 with two trial builds and `dumpsys connectivity`.
