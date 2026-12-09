# B-0509: On Windows a connect and a disconnect take long, and a connect reads Disconnected midway

Domain: vpn, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-18, the person, debug build of 93ef26c6 run elevated (the core in-process; the installed
GlitchVpnCore service was stopped)
Related: B-0503, B-0486, B-0502

## What happens

Connecting and disconnecting on Windows take noticeably long. While connecting, the button reads
«Connecting…», then «Disconnected» for a couple of seconds, then the connection comes up. The person
judged by the button, not by what the core reported.

## What should happen

The button goes from Connecting to Connected with nothing in between, and a connect and a disconnect take
about as long as the engine itself needs.

## How to see it

Windows, the debug app run as administrator, connect to any server and watch the button; disconnect.
On 2026-11-18 the hotspot's switch was on (B-0486), so the core also received the hotspot's sharing state
on the engine's connecting event.

## Evidence

The person's words only, so far; no timings and no log.

## Notes

Suspects, none checked: the start held until the previous adapter's close returns (B-0503's adapter
gate) and how long Wintun takes to close and create; a status the plugin or the core emits between
`connecting` and `connected` (a failed first attempt retried, a reattach replaying `disconnected`); the
hotspot's work on the connecting event; how the home maps the statuses to the button.

## Diagnosis, 2026-11-18 (read from the code, not seen live)

The mid-connect Disconnected comes from a connect made while a stop is still running. The plugin's
`disconnect()` emits `disconnecting`, tells the core to stop and returns; the core stops in a goroutine
(`internal/core/engine_session.go:186-203` at 02b4465: the tun2socks stop and the xray close, each waited
on up to 5 s, then the adapter's close) and emits 505 only at the end. A `connect()` in between found
`disconnecting`, forced `disconnected` and went on (`lib/glitch_vpn_core.dart` ~1198 at v0.2.29); the old
stop's 505 then arrived during the new connect, and `_onCoreEvent` emitted it as `disconnected` with no
check that it belonged to the replaced session. The home's `_reconnect` (a server picked while connected,
a routing change) disconnects and connects at once, and a connect tapped while the button reads
Disconnecting takes the same path. A connect from a settled Disconnected has no such source.

The time a connect takes on Windows goes to: the adapter gate (a start waits up to 30 s for the previous
adapter's close), the wait for the new interface (`configureTunV3`, up to 50 × 200 ms), and the
pre-resolve of each server host one after another (up to 3 s each). A disconnect: the two 5 s waits and
the adapter's close. None of these was timed.

Fixed in the plugin (0ecad92): a connect waits up to 15 s for a stop in progress to report its end before
it starts, and forces the cleanup as before only when no report comes. An app-side wait for the same was
built and dropped, since the plugin owns the status.

Still open: the slowness, which needs timings from a live run — the core log's `[tun]`, `[tun2socks]`,
«stop timed out after 5s», «interface … not present yet (n/50)» and pre-resolve lines, with the status
events' times; and whether the hotspot's sharing changes at connecting add to it (repeat with its switch
off). Proposed for the core: tag 505 with the session it ends, so a late one can never end a newer session.

## Timings, 2026-11-18 (the person, oss a903b569, plugin v0.2.30)

A connect takes about 5 seconds and a disconnect about 3, by the person's count. Whether the hotspot was
on is being asked: with it on, the core moves Windows' sharing to the tunnel and back on each of them.
The plugin's review left one gap open: a stop that outlives the 15 s wait still lets its late report
land in the next connect; the core tagging 505 with its session closes it whatever the timing.

## Where the seconds go, 2026-11-18 (read from the code, not timed)

The hotspot is ruled out: with its switch off a connect is at most a second faster. On the shipped
sing-tun layer (`Makefile:42`) neither a connect nor a disconnect has a fixed sleep on the path where
nothing fails; the time is in calls outside the code, in order. A connect (xray): `BuildConfig`'s
pre-resolve of each pool host one after another, 3 s cap each (`xrayconfig.go:114-160`), `cfg.Build()`
and `Instance.Start()` (`xray.go:253-270`), then the Wintun create and `configure()` with addresses, DNS,
routes, WFP and a resolver flush (sing-tun fork `tun_windows.go:47-197`). mihomo instead runs one
synchronous `ApplyConfig` (`engine_mihomo.go:411`). A disconnect (xray), all in sequence under
`coreMutex`: the TUN close with `WintunCloseAdapter`, WFP close and a resolver flush (`xray_tun.go:211-228`),
then `Instance.Close()` (`xray.go:379-398`); mihomo runs `Shutdown` and then a second, empty
`ApplyConfig` (`engine_mihomo.go:525-542`). The app and the plugin add about 0.1 s.

The core's Info log already brackets each step: `[Xray] Parsing link(s)` → `Starting core` (BuildConfig)
→ `Core initialized` (`Instance.Start`) → `Starting the TUN layer` → `[tun] sing-tun stack started`
(gate, Wintun, configure); on a stop `[Generic] stopStats` → `[tun] sing-tun stack stopped` (the TUN
close) → `[Xray] Core stopped` (`Instance.Close`). The log screen's level is Off at every launch; set it
to Info before the connect, and share only these lines (per-connection and DNS lines name hosts).

Changes proposed for after the timings: report 505 once traffic, routes and DNS are gone and let the
adapter's removal finish behind the adapter gate; close xray alongside the device rather than after it;
resolve the pool's hosts in parallel with a bound; create the Wintun adapter while the config builds
(a split in the sing-tun fork); keeping the adapter across sessions is the largest win and the person's
decision, since the hotspot reads the adapter's presence.

In the tun2socks layer only (not shipped by default): a stop's `cleanupTun` waits 50 × 200 ms for an
adapter `engine.Stop` already removed (`tun_windows_config.go:56-78`, `:340`).

## Timings from the core's Info log, 2026-11-18 (the person, xray over VLESS/XHTTP, oss 28ad9398)

A stop, a start and a stop, from the log screen's Share:
- Stop 1: `stopStats` 29.441 → `sing-tun stack stopped` 32.032 (2.59 s, the TUN close) → `Core stopped`
  at once.
- 0.89 s from `Core stopped` to `Initializing core`: the plugin's wait for the stop's report and the app's
  work before the core is called.
- Start: `Parsing link(s)` → `Starting core` 0.06 s (BuildConfig, pre-resolve included); `Core
  initialized` at once; `Starting the TUN layer` 32.981 → `sing-tun stack started` 35.783 (2.80 s: the
  adapter gate, the Wintun create and `configure()`); liveness up 0.28 s later.
- Stop 2: `stopStats` 42.806 → `sing-tun stack stopped` 42.919 (0.11 s).
The first connect fell out of the 500-line ring. Nearly all of a connect is the TUN layer's start, and a
stop's TUN close ranges from 0.1 to 2.6 s; whether ICS holding the adapter (the hotspot on) made the slow
one is not known.

Next, proposed to the person: log lines around the Wintun create, `configure()`'s steps and the adapter's
close in the next core release, then decide on keeping the adapter between sessions with numbers.

A second cycle the same day: the TUN layer's start 5.35 s and 2.85 s, its close 1.35 s and 2.92 s; the
config and xray again about 0.1 s. Across both logs the start runs 2.8 to 5.4 s and the close 0.1 to 2.9 s,
which is Windows' time, not the engine's. Taken into work: timing lines inside the TUN layer's start and
stop in the core, then a decision on keeping the adapter between sessions.

## Released, 2026-11-18: timing inside the TUN layer

sing-tun fork v0.4.28-glitch.7 (2523615), core v0.2.30 (d298a3b), plugin v0.2.32 (36309b3), app pin
93f945cc, with Logs keeping 2000 lines (ad5ffa13). At Info the log now has `[tun] <step> in <N>ms` for the
server lookup, the adapter gate, the Wintun create (or open) and session start, each part of `configure()`,
the stack's start; on a stop the stack's close, the UDP flows, each part of `NativeTun.Close` and xray's
close; mihomo's ApplyConfig and teardown; and Wintun's own messages as `[tun] wintun HH:MM:SS.mmm: …`.
Two reviews, none blocking. Waits on: one cycle timed by the person.

## Found, 2026-11-18: Wintun's create and close are the seconds

The person's cycle on core v0.2.30 (xray, two connects and two stops): `wintun adapter created in
5448ms` and `3079ms` (Wintun: «Using existing driver 0.14», then «Creating adapter» until the create
returns); `wintun adapter closed in 2212ms` and `2882ms`. Everything else is milliseconds: the session
start 1 ms, addresses, DNS, routes and the resolver flush about 10 ms together, the strict route's WFP
filters 180-250 ms, the config and xray's start and close under 0.3 s. The adapter's device install and
removal (PnP, every binding on a new adapter) is the whole delay; the machine carries Hyper-V, WSL
mirrored and Docker, whose filters bind to every new adapter.

Proposed to the person: keep the adapter while the app runs — create it once, end only the session on a
stop, open it again on the next connect, and close it when the app quits (the window already hidden) —
for a connect of about 0.4 s and a stop of about 0.1 s. The cost: a disconnected «GlitchVPN» adapter in
Network Connections while the app runs with the VPN off (no network named for it without a session); one
adapter shared by xray's and mihomo's paths (core and the sing-tun fork); the hotspot's tunnel check
reading the session, not the adapter. Waits on the person's decision.

## Card

Goal: a connect and a stop on Windows take well under a second, by keeping the tunnel's adapter for the
life of the process that runs the core — the GlitchVpnCore service from boot to shutdown, or the app
itself while it runs — created in the background when the core starts, never on a connect. Decided by
the person, 2026-11-18: a disconnected «GlitchVPN» adapter stays visible in Network Connections.
Out of scope: Android and the TV; a Wintun build of our own (Wintun's software device lives as long as
the handle that created it, `SwDeviceCreate` in wintun `api/adapter.c`, so «forever» means the process's
life); the hotspot's own features.
Domains: vpn — the core (an adapter keeper: create at init on Windows when elevated or in the service,
hold the creating handle, close it when the process ends; xray's and mihomo's sessions open the kept
adapter, start and end a session on it, and leave no address, route, DNS or WFP filter behind on a stop;
`desktopAdapterGate` and B-0503's one identity stay), the sing-tun fork (open an existing adapter rather
than create, and close only what a session opened; today `New` already opens one that exists), and the
core's hotspot tunnel check (`hotspot_sharing.go`: the tunnel counts while a session runs, not while the
adapter exists). The plugin and the app change only if the core's init needs a call it does not get today.
Contract: none outside the core; the plugin's and the app's calls stay.
Design: none.
Copy: none.
Flows: the person's walk on Windows, elevated (no adapter can be created in this session).
Done when: the core's gate and smoke pass; a test with a fake Wintun shows one create per process and a
session per connect on the same adapter for xray and mihomo; the person's timed cycle shows a connect's
TUN layer and a stop's close each in tens of milliseconds, the adapter disconnected and without addresses
or routes after a stop, the hotspot sharing and blocking as before, and quitting the app removing the
adapter where the app owns it.
Base: core origin/main d298a3b (v0.2.30), fork v0.4.28-glitch.7, app oss at the commit that adds this card.

## Released, 2026-11-18: the kept adapter

sing-tun fork v0.4.28-glitch.8 (bfc7839), core v0.2.31 (99f62b9), plugin v0.2.33 (3e64cad), app pin
f12a7a3c. The core keeps «GlitchVPN» for its process (the service, or an elevated in-process core),
created in the background at init; sessions start on the creating handle (no open by name); a stop clears
the routes and addresses the session set (NetMgmt routes, manual addresses) and its DNS; a name another
process holds fails the connect before either engine builds, with the reason in the status; a lost
adapter is created again within one connect; strict route finds the adapter by LUID; the hotspot counts
the tunnel only while a session runs. Reviews: design (xhigh) and security, then a re-review — one
blocking (the keeper in the tun2socks build), the rest fixed; the last round's fixes were not reviewed
again. Nothing of it has run against a real adapter.

Waits on: the person's walk (below).

## Walk, 2026-11-18 evening (core v0.2.31, plugin v0.2.33)

The first connect on the kept adapter took 65 ms in the TUN layer (session start 1 ms, the clear 3 ms,
configure about 25 ms, the strict route's filters 36 ms) and its stop 8 ms. Every later connect failed at
the route add: «Failed to start: [Xray] open tun: The object already exists». The stop had left one route
of the session's, `224.0.0.0/3 via 198.18.0.2, NetMgmt, metric 0` (the last part of the split default
route): the fork's clear skipped NetMgmt routes whose destination is multicast, and 224.0.0.0/3 starts
there. Windows' own routes on the idle adapter are all Local (255.255.255.255/32, 224.0.0.0/4,
169.254.0.0/16 and an APIPA /32, ff00::/8, fe80::/64). No leak: the route sat on a disconnected adapter.
Fixed in the fork (b3654a4): the protocol alone decides.

## Done, 2026-11-18

The person's walk on a local build (core a335362 with fork glitch.9, linked through
`LIBGLITCHCORE_LOCAL`): four xray cycles and three mihomo cycles in a row, every connect through. The
TUN layer's start took 26-82 ms on xray (from 2.8-5.7 s) and mihomo's whole `ApplyConfig` 104-253 ms; a
stop took 8-83 ms on xray (from 0.1-2.9 s) and 32-55 ms on mihomo. After a stop the adapter holds only
Windows' own routes (Protocol Local) and addresses (WellKnown). The hotspot shares and blocks as before;
quitting the app removes «GlitchVPN». The mid-connect Disconnected was fixed in plugin v0.2.30.

Released as sing-tun fork v0.4.28-glitch.9, core v0.2.32 (a335362), plugin v0.2.34 and the app's pin.
Found along the way and filed: B-0504 (reopened), B-0505, B-0513, B-0514.

## Cost

Diagnosis: the connect flicker domain-dev (Sonnet) 174k tokens, 68 calls, 6 minutes; the time budget
domain-dev (Sonnet) 221k, 68 calls, 7 minutes. Timing lines in the core and the fork, domain-dev
(Sonnet) about 336k over three rounds, 73 calls, 30 minutes; its review (Opus, high) 124k, 54 calls, 10
minutes, none blocking. The kept adapter, domain-dev (Sonnet) about 1.03M over four rounds (the build,
two reviews' fixes, the CI log leak), 131 calls, 45 minutes; reviews (Opus): design (xhigh) 212k, 70
calls, 16 minutes, one blocking; security 144k, 30 calls, 8 minutes, none blocking; re-review (xhigh)
243k, 81 calls, 19 minutes, none blocking; the route clear (high) 60k, 12 calls, 2 minutes, none
blocking. The live walk found the leftover route the reviews and tests had not; the coordinator fixed
it and the route-add loop in the fork.
