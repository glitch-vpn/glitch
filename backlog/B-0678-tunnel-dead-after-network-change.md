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
it comes back; whether it recovers by itself, and after how long, is being tested.

## Notes
«Connecting lags», the person's other symptom, needs a log of a connect: not explained here. Questions for the person:
does toggling the VPN fix it at once; does it happen on entering Wi-Fi, on leaving it, or both; does it come back by
itself within 2–15 min.
