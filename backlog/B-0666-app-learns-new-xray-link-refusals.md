# B-0666: The app does not know three links core v0.2.39 refuses on xray

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-12-06, the coordinator, bumping the plugin pin to v0.2.41 (core v0.2.39)
Related: B-0460, B-0664

## What happens
Core v0.2.39 refuses on xray an xhttp link whose `extra` is not JSON, whose `downloadSettings` lacks an address, a
port or an xhttp transport, or whose `extra` holds an `env:` value. One refused link fails the whole xray pool, and
the app's own checks (`xrayCarries`, `engineCarries` in `lib/data/vpn/engine_support.dart`, `narrowToEngine` in
`lib/data/repositories/active_connection.dart`) do not know these three, so `auto`, Auto across providers and
Favourites' Auto put such a link into an xray pool and the whole connect fails instead of leaving that link out.

## What should happen
The app's checks refuse the same links the core refuses, by the same rules: `auto` moves such a group to an engine
that carries it or to none, a pool leaves the link out and names it as left out, and a pinned engine keeps the rest.
What mihomo does with the same `extra` is checked against the core's mihomo parser, not assumed.

## How to see it
A subscription with two VLESS xhttp servers, one with `extra={"downloadSettings":{"port":443}}`; connect Auto across
the provider on xray.

## Evidence
`docs/map/vpn.md`, the paragraph on what xray refuses; libglitchcore commits `e5d0d55`, `ab42bc8`, `5fda65a`.

## Notes
Before v0.2.39 the first link crashed the core on its first dial, and an `extra` that was not JSON was dropped
silently, so such links never worked; the change is that one of them now fails its pool.
