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

Decided with the person, 2026-11-16:
- the mode is a connection setting: Settings › Connection, «Mode: VPN / Proxy / System proxy». System
  proxy is on Windows only, and Android has VPN and Proxy. The port, login and password sit under it, with
  copy and regenerate;
- Home holds no switch, but shows the mode when it is not VPN, in the status line («Proxy ·
  127.0.0.1:10808»). Info shows the address and the credentials with copy;
- advanced desktop has a chip for the current mode in the bottom status bar (K4) that switches it;
- simple, phone and TV keep it in the settings alone;
- «Allow connections from the local network» (off by default, authentication only) is drawn as an option.
  The person is unsure, and judges it on the frames.

## The person's review of the first drawing, 2026-11-16

- No inline fields: the settings list holds the mode's segments alone, and a «Proxy» row with the value
  in force opens a drawer on the desktop or a sheet on the phone. That holds the port, Auth, the login,
  the password (regenerate, copy) and «Listen on»: localhost by default, each interface found with its
  address (Wi-Fi, Tailscale, Ethernet…), or all interfaces. Off localhost, Auth cannot be switched off.
- Auth is on by default, with generated credentials.
- Advanced names things in the field's terms, with no explanations.
- Home: in a proxy mode the status's address is a link-button, which opens a drawer or sheet with the
  address and the credentials to copy.
- Disconnected in a proxy mode reads «Proxy not running».
- Android's Always-on lockdown: a warning by the mode when the app's network reports blocked
  (`onBlockedStatusChanged`), or when the last VPN session saw lockdown on.

## Note, 2026-11-18 (B-0486)

The hotspot's switch (NS14, K15) is drawn as the last row of the Connection mode block. Until that block is
built, the app holds the switch alone in simple's Connection tab (Windows only) and as its own block in
advanced; building the mode block moves the switch into it. The pages and `docs/map/design-index.md` still
say the rail's hotspot item goes away in the proxy modes; the decision of 2026-11-17 keeps it, and the pages
follow at the next design pass.
