# B-0068: M2: The core reports and accepts everything the v1 screens draw

Domain: vpn
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none

## Goal

One core tag and one plugin tag carry what the v1 screens need from the engines, each change tested in
its own repository and shown in the plugin's example app.

## Done when

A core tag (`v0.2.0`) and a tagged plugin version carry every card below; the app pins that plugin (with
B-0087) and its vpn tests pass.

## Depends on

Nothing. Runs beside B-0067. Gates B-0073, B-0074 and the installer in B-0076. Each card's `Lands in:`
names its repository; a change comes back here as a new ref.

## Cards

- B-0013 The plugin comma-joins a single routing tier, so a regexp may not hold a comma
- B-0088 The core drops its legacy rule keys, and a comma cannot break a mihomo rule line
- B-0089 The core's versions never throw, and include mihomo's
- B-0090 `connect()` refuses with a code
- B-0091 Log lines and connection events carry the core's time, level and component
- B-0092 Every engine's log line arrives with its real level
- B-0093 No secret leaves the core in a log line
- B-0094 xray's access log runs only for the inspector, and every detour form is read
- B-0095 mihomo's inspector reports the inbound and rejected connections
- B-0096 Downloaded and uploaded mean the same on every engine
- B-0097 The exit-address echo bypasses the routing rules
- B-0098 A failed ping run says why
- B-0099 The Windows build carries the service binary
- B-0065 (private)
- B-0066 (private)
- B-0100 AmneziaWG refuses proxy mode in the core
- B-0101 IPv6 travels through the Android tunnel
- B-0102 A system start or always-on never leaves a tunnel with no engine
- B-0103 The notification's words come from the app
- B-0177 The core routes a rule to a named server or group, and chains servers
- B-0173 The core connects VMess links
- B-0176 AmneziaWG 3.x configs connect
- B-0179 The core blocks traffic outside the tunnel on Windows
- B-0174 The core connects TUIC links
- B-0175 The core connects AnyTLS links
- B-0196 The core's mihomo is five releases behind
- B-0211 A raw WireGuard config in a balanced group makes the whole pool one link to the core
- B-0104 Release core v0.2.0 and a tagged plugin

## Notes

The person, 2026-10-21: the coordinator pushes the core's and the plugin's commits and tags itself
(their releases run in CI), reviews every change to them closely because both are public, and bumps
the app's pin.
