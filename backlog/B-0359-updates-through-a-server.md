# B-0359: «Through a server» for subscription and geo updates needs a way through the core

Domain: vpn, data, app-ui
Kind: idea
Weight: gets in the way
Found: 2026-11-05, the B-0315 build
Related: B-0315, B-0065
Milestone: B-0072 (M6)
Lands in: libglitchcore, glitch_vpn_core_plugin, then this app

## What happens

B-0315's «Through a server» cannot be built in the app: on Android the plugin always excludes the app's
own package from the tunnel, the only loopback SOCKS is a whole core session (`connect(proxyPort:)`,
`BUSY` while a tunnel runs), and with no tunnel there is no way to fetch through a link without a session
the home would show as connected. On Windows the app's own HTTP enters the tunnel when one is up.

## What should happen

The app can fetch a subscription or a geo file through a chosen server, with or without a tunnel up,
without the home showing a connection: a core and plugin call for it (a loopback inbound beside the
session, with per-session credentials as B-0065 requires, or a headless fetch through a link). Until it
lands the choice is not drawn.
