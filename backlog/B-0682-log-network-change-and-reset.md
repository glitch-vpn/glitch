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
