# B-0307: Every debug build opens the core's profiler on loopback

Domain: vpn
Kind: debt
Weight: minor
Found: 2026-10-28, the VPN-checker walk on the phone (B-0065)
Related: B-0065
Milestone: B-0068 (M2)
Lands in: glitch_vpn_core_plugin (new ref), then this app

## What happens

`GlitchVpnCore.initialize` sets `GLITCH_PPROF_ADDR=127.0.0.1:6060` whenever `kDebugMode` is on, and the
core's `maybeStartPprof` then serves `net/http/pprof` and expvar there, without credentials, for the
life of the process. On a phone any other app can read the engine's profiles and variables while a
debug build runs. A release build never sets the variable, so it does not open the port.

## What should happen

The profiler opens only when a developer asks for it for one run (a `--dart-define` or an environment
variable they set), not in every debug build; the plugin's README says how.
