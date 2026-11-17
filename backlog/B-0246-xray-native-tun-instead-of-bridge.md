# B-0246: One TUN for both engines, on sing-tun, in place of the tun2socks bridge

Domain: vpn
Kind: idea
Weight: gets in the way
Found: 2026-10-26, reading Xray-core v26.3.27..v26.10.21 for the engine bump (B-0243)
Related: B-0235, B-0244, B-0243

## What happens

On xray the core bridges the platform TUN through tun2socks (our fork) into the xray instance. Xray now
has a TUN inbound with its own TCP/IP stack (#7130), takes the Android/Linux fd through
`XRAY_TUN_FD`, drives Wintun on Windows with `autoSystemWfpBlockLeak` against DNS and traffic leaks, and
counts traffic itself.

## What should happen

Decide, by a spike, whether xray's TUN inbound replaces the bridge for xray. What the bridge does today
and the inbound would have to cover: dispatch by tag into the instance (app traffic, force-proxy, the
exit echo) with sniffing; direct versus proxied by process name; the server IPs excluded; DNS hijacked
to the core's resolver; the per-session UDP timeout and MTU; the connection inspector (event 402) and
the stats events (300) from inbound counters; marking the engine's own sockets (`DirectInterface`,
`SendThrough` on Windows); the Wintun adapter, routes and DNS on Windows; the Android fd hand-off.
mihomo keeps its own TUN (sing-tun), so the core would have one TUN path per engine and no tun2socks.

## Notes

Not a drop-in swap; the win is one dependency and one fork less, and xray's leak blocking on Windows.

2026-10-27: on Android mihomo runs on its own sing-tun (the bridge only with
`GLITCH_MIHOMO_ANDROID_BRIDGE=1`); on Windows it uses the bridge for the Wintun conflict, so replacing
the bridge for xray alone keeps the fork for Windows. The spike counts eventfds across sessions on
xray's own stack too: B-0276's leak is gVisor's `fdbased` stop fd, and the inbound may build on the
same.
The reason mihomo is bridged on Windows is two Wintun bindings in one binary: sing-tun's own and
wireguard-go's (`golang.zx2c4.com/wintun`, through tun2socks) fought over the adapter («duplicate
name», the device-installation mutex; `tun2socks_bridge.go`). xray's inbound drives Wintun through its
own binding, so the spike checks it beside the bridge mihomo keeps, in one process, start after start.

2026-10-28, the person: on Android mihomo left the bridge because fake-ip stopped resolving addresses
through it; the `packages.xml` block the core's comment (`engine_mihomo_bridge_multi.go`) gives was not
the main reason. The comment is corrected in the core.

## Decision, 2026-11-05

The person: one TUN layer for both engines. xray's own TUN inbound is not that layer — it binds Wintun
through `golang.zx2c4.com/wintun`, so beside mihomo's sing-tun the binary would still hold two Wintun
bindings, the conflict above. Instead sing-tun (the `glitch-vpn/sing-tun` fork mihomo already runs on)
holds the TUN for both: mihomo natively, xray fed by the core from sing-tun's stack into its dispatcher
where tun2socks feeds it today. The tun2socks fork and its Wintun binding go; both engines share one
sing-tun version by construction. sing-tun's process lookup by connection is the base B-0342 builds on.
Start with a spike that covers the list in *What should happen*; B-0342 follows on it. Dropping the awg
engine (being measured, 2026-11-05) removes amneziawg-go's Wintun binding as well.

## Spike, 2026-11-05

libglitchcore branch `spike/sing-tun-for-xray` (4706618 feeds xray from a sing-tun gVisor stack; c1c98ac
removes the tun2socks bridge and runs mihomo's native TUN on Windows). Stack-level tests pass (TCP across
the MTU, UDP pairing and timeout, fake-ip DNS, the process split, ICMP answered inside, nothing after the
session ends) in all four CI compositions, with -race and the smoke suite; nothing was walked with a real
adapter. Production code +460 / −1169.

- sing-tun has no process lookup by connection: xray keeps the core's own `procname`; native mihomo uses
  its own. The Decision above is corrected on that point.
- With tun2socks gone, `golang.zx2c4.com/wintun` is still linked through xray-core itself but never
  loaded; one Wintun runs. With the awg engine kept, amneziawg-go loads wintun.dll from disk beside
  sing-tun's embedded copy — the old conflict, for awg sessions.
- sing-tun and sing are GPL-3.0: every xray composition becomes a GPL combined work, against the core's
  promise of GPL-free xray and awg compositions. The shipped app already links mihomo.
- sing-tun's gVisor TCP buffers are 20 KB against tun2socks' 4 MB: throughput to measure.
- mihomo native on Windows evaluates `PROCESS-NAME` in tier order, so a process-direct app no longer meets
  every block unless mihomoconfig writes them blocks-first (B-0342).

The person, 2026-11-05: the GPL change for xray compositions is accepted, and awg goes (B-0349), so the
fork needs no wintun.dll patch. Lands after B-0349.

The person, 2026-11-05: tun2socks is not deleted. sing-tun is the default TUN layer for both engines, and a
build flag keeps the alternative: xray and mihomo both on the tun2socks bridge with its own Wintun binding
(`golang.zx2c4.com/wintun`), as today. One layer per build, never both in one binary, so the two-Wintun
conflict cannot come back; CI builds and tests both variants. The spike's second commit (removing the
bridge) becomes making it a build variant instead.


## Taken next, 2026-11-16

The person restated the decision: the core builds in two variants, one TUN layer per binary.
- **The main one:** sing-tun, our fork, for both engines, with no tun2socks. The single sing-tun owns
  Wintun, so the conflict between the two Wintun bindings cannot arise.
- **The alternative:** tun2socks for both engines, with its own Wintun on Windows.
B-0349 is done, so nothing blocks this. It follows B-0481, whose IPv6 refusal is built into both stacks
first, so both variants carry it.

## Card
Goal: the core builds in two variants with one TUN layer each. The main one runs both engines on our
sing-tun fork: mihomo natively everywhere, Windows included, and xray fed from sing-tun's gVisor stack
into its dispatcher. The alternative, behind a build tag, runs both engines on the tun2socks bridge with
its own Wintun binding, as today. Nothing a user sees changes, except throughput, which is measured.
Out of scope: B-0342's change of process-rule order (today's order is kept here); the eventfd leak
(B-0276) unless the change fixes it on the way; the plugin's choice of which variant it ships beyond the
main one.
Domains: vpn (libglitchcore: the TUN layers, the bridge as a variant, the engines' wiring, the Windows
adapter, routes and DNS; CI builds and tests both variants), then the plugin's pin and the app's pin.
Contract: none new across the plugin; the engines' behaviour on every surface listed in *What should
happen* holds in both variants:
- dispatch by tag with sniffing;
- the process split;
- the server addresses excluded;
- DNS hijacked to the core's resolver;
- the UDP timeout and the MTU;
- the inspector (402) and the stats (300);
- the engine's own sockets marked;
- Wintun, routes and DNS on Windows;
- the Android fd;
- the IPv6 admission (B-0481) and the ICMP drop.
Process rules keep today's order, block over direct over proxy, on native mihomo on Windows as well, so
mihomoconfig writes them in that order.
Design: none.
Copy: none.
Flows: AF-01 and AF-02 on the phone and the stick, connect through xray and mihomo servers; on Windows
the person's elevated walk (M12).
Done when:
- each surface above has a test in the main variant, and the existing ones pass in the alternative;
- CI builds and tests both variants in every composition;
- no binary holds two Wintun bindings, shown by its symbols;
- throughput through sing-tun is measured against the bridge (the spike saw 20 KB TCP buffers against
  4 MB);
- a separate review;
- the release chain to the app's pin;
- a walk on the phone and the stick.
Base: libglitchcore at v0.2.22; the spike `spike/sing-tun-for-xray` (4706618, c1c98ac on a 2026-11-05
base) is the reference, not the base.

## Run 1, 2026-11-17

`b0246/one-tun-per-variant` from v0.2.22, unpushed:
- 0fc0f14..79b5250: tun2socks is the `with_tun2socks` variant for both engines; in the main variant
  mihomo runs its own TUN on Windows too, and process rules lead its rules blocks-first; CI builds both
  variants.
- 9ea21ef..e925943 fix what native mihomo on Windows lost against the bridge:
  - a process-direct app's address blocks meet its named flows, the name looked up at the direct
    resolver and refused when it fails or any address is blocked;
  - the Windows adapter takes sing-tun's strict route, so port 53 on any other interface is closed to
    every process but the core, with the hijack answering on the adapter;
  - `TUN_LAYER=tun2socks` builds the alternative;
  - one Wintun binding means one that drives the adapter in a process: in the alternative, sing-tun's is
    linked through mihomo's listener and never loaded.

Run 2 moves xray onto sing-tun's stack, so the main variant links no tun2socks.

For the elevated Windows walk (M12):
- the WFP filters come and go with the session, and none survive a crash;
- a LAN resolver's :53 is answered by the hijack;
- local-network-direct and LAN access still work;
- the adapter shows DNS 198.18.0.2 and metric 0;
- on a host whose TUN has no IPv6, IPv6 is blocked for every process but the core, LAN IPv6 included;
- the process lookup through `GetExtendedTcpTable`;
- throughput.

- Cost: domain-dev (Sonnet), about 270k tokens, 113 tool calls, 29 minutes; then about 325k, 146 calls,
  51 minutes in all with the fixes.

## Run 2, 2026-11-17

dd3b26a..ec02e78 on the same branch: xray runs on sing-tun's gVisor stack in the main variant, which
links no tun2socks on any target. In the main full Windows binary sing-tun's `internal/wintun` is the
one binding that creates an adapter; `golang.zx2c4.com/wintun` is linked through xray-core's tun,
wireguard and masque proxies, which the core never configures, and `wintun.dll` is not loaded after an
xray session. Each surface on the card has a test in the main variant. CI guards that the main variant
links no tun2socks, and the Windows binary holds no tun2socks symbols.

Measured:
- **Throughput.** On a WSL2 Linux TUN, one download flow ran at half speed with the fork's 20 KiB TCP
  buffers; 256 KiB and up brings it level. The fork's buffers go to 256 KiB default, 4 MiB max, before
  the release.
- **Eventfds.** Steady over 25 sessions on the fd path.
- **Size.** The release DLL is 65.3 MB against 70.2 MB with tun2socks.
- **The TUN's own address.** An echo request to it is answered by the operating system before the TUN,
  so nothing outside reaches it.

- Cost: domain-dev (Sonnet), about 436k tokens, 194 tool calls, 54 minutes.

## Review, 2026-11-17

A domain-reviewer (Opus, xhigh) measured both repositories by probes, mutations and benchmarks.

Blocking:
- one stalled UDP flow freezes the stack: `NewPacket` writes into xray's pipe on the delivery goroutine
  (6 datagrams on the phone, 380 on amd64; 32-bit ARM's pipe holds none);
- native mihomo's DIRECT looks a direct app's name up again and can dial a blocked address the rule
  never checked.

Should fix:
- three mutations leave the suite green (xray's process rules, the force-proxy inbound, the native
  guard's wiring);
- native mihomo keeps local networks on the Windows TUN;
- the fork's strict route blocks all IPv6, link-local and loopback included, when the TUN has none
  (mihomo's on an IPv4-only host);
- a failed adapter setup leaves the WFP session and DNS blocked machine-wide;
- the download gain comes from the send buffer and the upload loss from the receive buffer, so only
  the send side is raised;
- the docs (the bridge's role, sing-tun's source in the notices).

For the person: the main Windows binary links two Wintun bindings, while one drives the adapter.

## Fixed after the review and released, 2026-11-17

Core (on main through 3821b97, tagged v0.2.23):
- a UDP flow gets its own bounded queue, so a stalled one holds no other (measured on the phone, arm and
  arm64);
- `DIRECT-CHECKED` dials and sends only to the addresses the blocks checked, TCP and UDP alike;
- the process rules and the force-proxy inbound are tested through the session's own wiring;
- local networks stay off native mihomo's routes when they go direct;
- the xray TUN's strict route lets local IPv6 through when local networks go direct, with its DNS held;
- a fake-ip test's xray instances no longer share a dialer across a start.

Fork (v0.4.28-glitch.4 and .5):
- TCP sends at a fixed 256 KiB and receives at 20 KiB: one download flow is 2.0–2.4× as fast as the
  stock buffers, uploads level;
- the WFP session closes on a failed setup;
- local IPv6 passes on request, with port 53 still blocked by an equal-port filter above the permits;
- the core's own IPv6 permit outweighs every block;
- the packet handlers are set before the NIC reads, a race on an Android fd that already holds packets.

Two separate reviews (Opus) cleared both. Native mihomo cannot take the local-IPv6 option without a fork
of mihomo: B-0490.

Found:
- the fork's `TestMipsWindowsReadFailureExitsReadLoop` panics (nil `SetRXChecksumOffload`) on every base;
- the fork's CI runs only on `main` and `dev`, so its `glitch` branch has no CI;
- the core's smoke suite fails in single-engine compositions, as on v0.2.22;
- `internal/linkrelay`'s `TestRelayCloseEndsLiveConnectionsAndReleasesTheLinkOnce` fails about 3 in 8
  runs in WSL.

Filed: B-0493 (the mips test), B-0492 (the fork's CI), B-0494 (the smoke suite), B-0495 (the link
relay's test).

- Cost of the fixes:
  - core run 3: domain-dev (Sonnet), about 330k tokens over five rounds;
  - fork: domain-dev (Sonnet), about 157k over four rounds;
  - reviews: Opus, about 470k + 561k, then a small one of 108k.

## Walked on the phone and the stick, 2026-11-17

qa, the app at 8d3a7461 (plugin v0.2.25, core v0.2.23), debug builds with the Marionette entrypoint.

Phone (arm64, MIUI), xray («Германия | server-a») and mihomo (the awg server), all passed:
- connect in 1.0–1.4 s on both, Info with an IPv4 and an IPv6 exit, no exception in logcat;
- split tunnelling on mihomo: one app out of the VPN's Uids after a reconnect, and back;
- reattach: Back ends the activity, the launcher finds the tunnel and its timer, no new connect;
- Chrome's first content in 0.9–2.0 s on both engines;
- 50 MB at 2.3–3.6 MiB/s on xray and 2.2–2.5 on mihomo, against 3.4–4.0 direct;
- UDP DNS to 8.8.8.8 and 1.1.1.1 answered on both, QUIC to youtube carried on both;
- IPv6 through the awg exit refused in 9–71 ms;
- three disconnect and reconnect cycles per engine: no fdsan abort, no double close, no tombstone, the
  process's descriptors level (198, then 201).

Stick (armeabi-v7a, Android TV 10), mihomo (awg):
- connect in about 3.3 s, disconnect in 3.0 s;
- HTTP through the tunnel at 2.4–2.7 MiB/s, against 5.0–5.6 direct; UDP DNS answered; IPv6 refused in
  about 0.1 s;
- TV Bro could not open an HTTPS page: B-0491;
- the stick then panicked in its Wi-Fi driver, in a loop with no Glitch process running; its Wi-Fi is
  off. Not walked there: xray (no server on the stick), split tunnelling, reattach, the reconnect cycles
  and the memory.

Not walked: AF-01, the elevated Windows walk, which is the person's (M12).


- Cost of the walk: qa (Opus, medium), about 240k tokens, 176 tool calls, 55 minutes.

## Walked on Windows, elevated, 2026-11-17

qa, the app at f4108779 (core v0.2.23, the 65.29 MB main-variant DLL), started elevated by the person;
xray and mihomo through «Германия | server-a» (vless xhttp), the engine chosen in Settings. All passed:
- connect in about 1 s on both; disconnect leaves no adapter, and the routes go back from 121 (xray) or
  93 (mihomo) to 54; the debug build ran a core of its own, and the installed service stayed stopped;
- the Wintun adapter (Wintun 0.14, MTU 1420, 198.18.0.1/30): 0.0.0.0/0 in split routes with 10/8,
  172.16/12 and 192.168/16 left out; DNS 1.1.1.1 on xray and 198.18.0.2 on mihomo, both hijacked;
- WFP: the session adds 16 filters on xray and 10 on mihomo on the ALE connect layers, and every one
  goes at disconnect (224 before and after);
- DNS to the router is blocked while connected (a 12 s timeout), and the system resolver answers in
  12 ms; the router's page and ping stay reachable;
- a process rule (`curl.exe` direct) takes curl outside the tunnel on both engines while other apps go
  through it;
- 50 MB at 37.3–37.8 MiB/s through xray and 29.7–29.9 through mihomo, against 28.9 (IPv6) and 40.3
  (IPv4) direct;
- IPv6 to a literal refused at once; the console held no exception.

Not walked: a reattach over the live tunnel, which needs the elevated app stopped from outside (the
person's checklist).

Found: B-0497 (xray's TUN inbound still tagged `tun2socks`), B-0498 (xray's Inspector names no process
for a process rule). Two Wintun bindings in one binary, the last «Done when» line, moved to B-0496.

- Cost of the walk: qa (Opus, medium), about 318k tokens over two runs, 125 tool calls, 17 minutes of
  walking.

## Done

Both engines run on one TUN layer, the fork's sing-tun, in the main variant; the tun2socks bridge is the
other variant. Released as core v0.2.23, plugin v0.2.25, app pin 8d3a7461; walked on the phone, the stick
and Windows elevated. Open after it: B-0491 (TV Bro on the stick), B-0496 (Wintun from the file beside
the core).
