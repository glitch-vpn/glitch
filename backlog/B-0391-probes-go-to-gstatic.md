# B-0391: Every session's liveness probe, balancer check and ping dial www.gstatic.com

Domain: vpn
Kind: decision
Weight: blocks a release
Found: 2026-11-13, the M8 plan (libglitchcore `internal/core/liveness.go:16`, `internal/pinger/pinger.go:19`,
`internal/xrayconfig/xrayconfig.go:45`, `internal/mihomoconfig/mihomoconfig.go:33`)
Related: B-0084, B-0142

## What happens

While connected, the core probes `https://www.gstatic.com/generate_204` through the tunnel for liveness and
for a balancer's health check, and every ping badge measures the same address. CLAUDE.md's hard rule lists
the only traffic the app starts on its own — subscriptions, a provider's routing profile and geo files, and
inside the tunnel one exit echo per session — and these probes are not on it; nor does
`docs/map/vpn.md` or the published landing page name them.

## What should happen

Waiting on the person: either the rule and the published pages name the probe address (as every
xray/mihomo client probes Google's generate_204), or the probe address is the user's to change like the
diagnostics' check addresses (B-0142), with the default named in both places.
