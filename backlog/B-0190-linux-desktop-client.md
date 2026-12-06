# B-0190: A Linux desktop client

Domain: vpn, platform, release
Kind: idea
Weight: gets in the way
Found: 2026-10-20, the v1 implementation plan
Related: B-0602, B-0603, B-0189
Milestone: after v1 (the person, 2026-12-06: Linux and macOS come after the release; on 2026-11-30 they had called it «an important platform» for v1)
Depends on: nothing
Size: L
Lands in: libglitchcore, glitch_vpn_core_plugin, then a new ref here

## What happens

The app runs on Android and Windows only.

## What should happen

A Linux desktop client, in v1. It needs the core's Linux build, the plugin's `linux/` folder, TUN and
its permissions, and the tray. This card is the parent of its units once they are cut.

## Notes

This machine has WSL2 to build and try it.

## What is there, 2026-11-30

- The plugin's `linux/` folder is the plugin template's stub (`glitch_vpn_core_plugin.cc`, 76 lines): no
  TUN, no engine. Its README lists Linux; the core is Go and is expected to build for linux/amd64, untried.
- The data layer is mostly free of Flutter: of `lib/data`'s 110 files, 18 import it, mostly for
  `foundation`'s annotations, plus the platform channels, `flutter_secure_storage` for the database key
  and the core plugin. Drift and Riverpod run without Flutter.

## The shape the person and the coordinator discussed, 2026-11-30

- A privileged helper holds the tunnel — TUN, routes, DNS — as a systemd service started as root, as
  `GlitchVpnCore` does on Windows; the app drives it and hands it the servers ready to connect.
- The app is the Flutter Linux build; packaging is an AppImage (B-0603).
- The Steam Deck is the first device it is tried on, with the person's own Deck (B-0602).

## Moved to v1.1
The person, 2026-12-03: v1 ships on Android, Android TV and Windows; this client follows in v1.1 (a new platform: the core's build, the tunnel's privileges, packaging, and on macOS the Network Extension with a paid developer account, notarisation and the user's approval of a system extension).
