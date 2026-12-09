# B-0682: The log says when the network beneath the tunnel changes and when the core resets its connections

Domain: vpn, platform
Kind: idea
Weight: gets in the way
Found: 2026-12-07, the person, after the B-0678 walk on a Pixel 9
Related: B-0678, B-0681

## What happens
Nothing in Info › Logs says that the plugin's service saw the network beneath the tunnel change, or that the core
reset its server connections, whether on that change or on its own schedule while the link reads down. The B-0678 walk
had to infer each reset from the goroutine and handle counts in the `Stats` line and from `dumpsys connectivity`.

## What should happen
A line when the network beneath changes (its transport: Wi-Fi, mobile data, Ethernet, none) and a line for each reset
with its reason (the network changed; the link read down, with the schedule's next step), so a log alone shows what
happened around a switch. No SSID, address or operator name in either.

## Notes
Lines in Info › Logs come only from the core (`LogEvent`, `emitLog`); the plugin's Kotlin side writes none, and the
core's reset logs nothing today (`internal/core/liveness.go`, `resetNow`). So the chain is the core first — the reset
logs its reason, and an export the service calls with the new network's transport, which logs it and resets — then
the plugin calling it instead of `nativeEngineResetConnections`.
The person, 2026-12-07: at log level Debug. Weighed: right for the detail (Android's network ids, the deferred reset, a
cancelled one), which an ordinary user does not need; the coordinator proposed one Info line per change and per reset,
since they are rare (a few an hour) and are the first thing a «the connection dropped» report needs, while a log sent
to a provider is usually at Info — sing-box logs its default-interface change at Info.

## Decision, 2026-12-07
The person agreed: one line at Info when the network beneath changes and one per reset with its reason; the detail
(Android's network ids, the deferred reset and its cancellations, the schedule's internals) at Debug.
Weighed: in Notes above — the Info lines are rare and are what a «the connection dropped» report needs.

## Card
Goal: Info › Logs shows one Info line when the network beneath the tunnel changes, naming its transport (Wi-Fi, mobile
data, Ethernet, none), and one Info line for each reset of the core's server connections with its reason (the network
changed; the link read down, with the schedule's next step). Android's network ids, a deferred reset and its
cancellation are Debug. No SSID, address or operator name anywhere.
Out of scope: the app's screens (the lines arrive through the existing log stream); Windows, unless its core already
resets on a route change, in which case that reset logs its reason too.
Domains: core (`libglitchcore`) — `resetNow` logs its reason, and one export the Android service calls with the new
network's transport, which logs the change and resets; plugin (`glitch_vpn_core_plugin`) — `DefaultNetworkFollow` calls
that export instead of `nativeEngineResetConnections`, and its Debug detail reaches the log through the core, since the
Kotlin side writes no line of its own.
Contract: the new JNI export (Android only, kept out of ffigen like the reset it replaces). `nativeEngineResetConnections`
goes if nothing else calls it.
Design: none. Copy: the log lines are the core's English.
Flows: a walk on the Pixel or the Redmi switching Wi-Fi and mobile data, the log read after.
Done when: the core's gate (`go test -p 4 ./...`, `go vet`, gofmt) with tests for each reason and the export; the plugin's
Kotlin tests for the transport mapping and the call; CI green; two reviewers on two other models; the core tagged and
released, the plugin released on it, the app's pin raised.
Base: libglitchcore `origin/main` 4a58287, glitch_vpn_core_plugin `origin/main` f48258b (0.2.47).

## Done
- Core v0.2.44: `b06e382` logs why each server-connection reset ran, `c4ebead` logs the transport of the network beneath
  the tunnel through `glitchEngineUnderlyingNetwork` (Android, outside ffigen), and never resets on a lost network.
- Plugin v0.2.48: `967597f` calls it from `DefaultNetworkFollow` with the transport mapped from `NetworkCapabilities`,
  reports a change whose reset a server switch cancelled, reads the capabilities inside a `try`; `fdf73e5` builds on
  core v0.2.44. The old reset export is gone from the core, the plugin and ffigen.
- App: the pin raised to v0.2.48, `docs/map/vpn.md` says which lines the log carries.
- Verified: the core's internal suite and smoke suite, the plugin's Kotlin unit tests, analyzer and tests, CI green on
  both (the core's after a rerun of one job, a race between two older tests, B-0694).
- Walked on the Pixel 9 (the Redmi has no SIM), 2026-12-09, a debug build of oss `4dbb361db` installed over
  `io.github.glitchvpn.debug`, connected to a VLESS Reality gRPC server, log level Debug. Wi-Fi off at 12:22:42: Info
  «network beneath the tunnel: none» (43.461) with no reset, Debug «deferred reset, network id …» naming the mobile
  network (43.588), Info «network beneath the tunnel: mobile data» and «reset server connections: the network
  beneath…» (44.589–44.590). Wi-Fi on at 12:23:23: the deferred reset on the Wi-Fi network's id (28.150), «network
  beneath the tunnel: Wi-Fi» and the reset (29.151–29.152). No «the link read down» line, since the link never read
  down; the tunnel stayed connected through both switches and carried traffic after (10.9 MB to 19.9 MB received).
  The log level was put back to Off, as the person had it.

## Cost
- Builder: Cursor, Grok 4.7 high, two rounds (the second stopped once for low memory and resumed).
- Reviewers: Claude Opus 5.5 (domain-reviewer, high, fresh context; 113k tokens, 40 tool calls, 5 min) and Gemini 4 Neon
  High through agy (two runs, the first refused `git -C`); no blocking finding, five should-fix and nits, all fixed.
