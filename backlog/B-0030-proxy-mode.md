# B-0030: Proxy mode is not a feature

Domain: vpn, app-ui
Kind: idea
Weight: gets in the way
Found: 2026-08-17, backlog item 41
Related: B-0031
Milestone: B-0075 (M11)

## What happens

The core takes `proxyPort` and `proxyAuth`; `VpnService.connect` passes neither and there is no
setting. A loopback SOCKS carried traffic out through the chosen node in the 2026-08-17 smoke test, at
the core level. awg rejects proxy mode.

## What should happen

A proxy mode the user can turn on, with authentication on by default and credentials neither
predictable nor logged: an open loopback SOCKS is an open relay for every other local app. Out of the
current phase's scope, by the person's call; it waits on their word.

## Decided, 2026-11-16

The person: proxy modes are v1, in M11, with credentials the user sets. Two modes beside the tunnel:
- **Proxy:** a local SOCKS/HTTP port with no tunnel, on every platform.
- **System proxy:** the same port written into Windows' proxy settings. Android has no system proxy; a
  user sets a proxy there by hand, per Wi-Fi network, so Android offers Proxy alone.
Authentication is on by default; the credentials are the user's to set, and unpredictable by default.
Where the switch lives is under discussion with the person: niche, and in Happ, INCY and Hiddify it is a
setting on the main screen.
