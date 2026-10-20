# B-0030: Proxy mode is not a feature

Domain: vpn, app-ui
Kind: idea
Weight: gets in the way
Found: 2026-08-17, backlog item 41
Related: B-0031
Milestone: B-0078 (After v1)

## What happens

The core takes `proxyPort` and `proxyAuth`; `VpnService.connect` passes neither and there is no
setting. A loopback SOCKS carried traffic out through the chosen node in the 2026-08-17 smoke test, at
the core level. awg rejects proxy mode.

## What should happen

A proxy mode the user can turn on, with authentication on by default and credentials neither
predictable nor logged: an open loopback SOCKS is an open relay for every other local app. Out of the
current phase's scope, by the person's call; it waits on their word.
