# B-0328: A split-tunnel whitelist with no installed app sends the engine into its own tunnel

Domain: vpn, platform
Kind: defect
Weight: gets in the way
Found: 2026-10-28, the domain review of B-0327 (read from the plugin at 129693c, not run)
Related: B-0327
Milestone: B-0067 (M1), with B-0327, which lets a provider's text reach it
Lands in: glitch_vpn_core_plugin (new ref), then this app

## What happens

In whitelist mode `GlitchVpnService.kt` (~528-552) ignores an `addAllowedApplication` that fails and
does not exclude the app's own package. When no listed app is installed, Android sends every app through
the VPN, Glitch's own process included, and the engine's connection to its server loops into its own tun:
the tunnel is dead. A user's direct-all rule for an app later uninstalled reaches it today; a provider's
`per-app-proxy-mode: on` (B-0327) would reach it from a provider's text.

## What should happen

The plugin never routes its own process into the tun: in whitelist mode the own package is never added,
and when no allowed application was added it falls back to the disallowed list holding the own package.
A test on the plugin's Android side, and a walk on the phone with a whitelist naming only absent apps.
