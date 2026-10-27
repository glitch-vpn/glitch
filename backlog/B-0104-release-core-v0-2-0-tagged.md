# B-0104: Release core v0.2.0 and a tagged plugin

Domain: vpn, release
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0068 (M2)
Depends on: every other card of B-0068
Size: S
Lands in: libglitchcore, glitch_vpn_core_plugin, then a new ref here

## What happens

The plugin has no version of its own (`0.0.1`, pinned by commit); the core's README claims VMess; the
plugin's Getting-Started pins `v0.1.1`.

## What should happen

A core tag `v0.2.0` and a plugin tag carrying every card of B-0068, with the plugin's
`libglitchcore_version` and sha; both pages corrected; the plugin tagged at every core bump from then
on.

## Gate, 2026-10-21

Before the core is tagged: build the natives (`make build`) and walk TUN mode on the phone with the
plugin's example app (xray, mihomo, awg: connect, traffic, DNS, IPv6, disconnect), because the core's TUN
path moved to in-process bridges (the local-listener fix) and has only unit and proxy-mode smoke tests.
Windows TUN needs the person's elevation.

Walk 1, 2026-10-21, core 1955346: `make build` succeeded (the GHCR builder image was refused, so make
built it; the working-tree Dockerfile is CRLF, so the local tag differs from the LF sha12). xray TUN
passed: traffic through the server, DNS, the VPN network, disconnect, no core listener. IPv6 failed
through that server (probably no IPv6 exit, not proven). mihomo failed to start and left the tunnel up
(B-0234). awg not walked: the subscription offers no AWG server. `go mod tidy` in the container moves
`github.com/miekg/dns` to a direct require. The next walk runs on the commit that will be tagged.

## Order to the tags, 2026-10-21

1. B-0234 (a failed mihomo start leaves the TUN up) merged on core main (7ae31b8).
2. `make build` on 7ae31b8 succeeded (all FFI targets built in `build_output/ffi`); walk TUN on the phone again (xray, mihomo; awg if a server offers it) once the device is connected.
3. Tag the core `v0.2.0`; let `release.yml` publish `libglitchcore-v0.2.0.zip`.
4. `p3/catch-up` (dfe3fb3..18262de: mihomo's home on Android, the contract catch-up, the
   notification counter and units) is merged on plugin main; bump `libglitchcore_version: v0.2.0` with its `libglitchcore_sha256`,
   push to plugin main, and tag the plugin.
5. The app pins that tag (B-0087).

## Done

Core v0.2.0 and the plugin were tagged; the app has since moved on to core v0.2.3 / plugin v0.2.3.
