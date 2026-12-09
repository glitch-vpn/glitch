# B-0391: Every session's liveness probe, balancer check and ping dial www.gstatic.com

Domain: vpn
Kind: idea
Weight: blocks a release
Found: 2026-11-13, the M8 plan (libglitchcore `internal/core/liveness.go:16`, `internal/pinger/pinger.go:19`,
`internal/xrayconfig/xrayconfig.go:45`, `internal/mihomoconfig/mihomoconfig.go:33`)
Related: B-0084, B-0142
Milestone: B-0401 (M9)

## What happens

While connected, the core probes `https://www.gstatic.com/generate_204` through the tunnel for liveness and
for a balancer's health check, and every ping badge measures the same address. CLAUDE.md's hard rule lists
the only traffic the app starts on its own — subscriptions, a provider's routing profile and geo files, and
inside the tunnel one exit echo per session — and these probes are not on it; nor does
`docs/map/vpn.md` or the published landing page name them.

## What should happen

The person, 2026-11-14: the probe address is the user's to change. One «Check address» setting in
Advanced → Connection (K15; the design draws the row first) holds it, by default
`https://www.google.com/generate_204` — the diagnostics list's first default — and the core's liveness
probe, a balancer's health check and every ping use it. CLAUDE.md's hard rule and `docs/map/vpn.md` name
the setting and its default. The core and the plugin take the address where they now hard-code gstatic
(`internal/liveness/liveness.go`, `internal/pinger/pinger.go`, `xrayconfig.go`, `mihomoconfig.go`).

## Done

2816b59d, d1c752b8, 4f43261f: `app_settings.probe_address` (schema 33), passed on every `connect` and
`measurePings`; the core's liveness probe and a balancer's health check take it through `connect(probeUrl:)`
(libglitchcore `engine.go:113`, `xray.go:173,243,330`, `engine_mihomo.go:372,406`), a ping through
`measurePings(probeUrl:)` (`pinger.go:34,160`); the gstatic defaults no longer run. K15's row on the desktop
and the phone, Advanced only. CLAUDE.md's hard rule names the probes.
