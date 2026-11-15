# B-0460: Service names are resolved once, through the path the person chooses

Domain: vpn, data, app-ui, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-11-15, the person, after B-0456
Related: B-0456, B-0457, B-0359, B-0380

## What happens

The names the app and the core resolve for their own work — a server's host and SNI, a subscription's
host, a DoH/DoT resolver's host (for a WireGuard outbound on mihomo it bootstraps through the system
resolver, B-0456's documented class) — are looked up wherever each piece of code happens to look them up:
some through the system resolver from the device, some inside the tunnel. «Download updates» (B-0359)
already chooses a path for subscription updates (direct, or through a server).

## What should happen

The person, 2026-11-15: ideally DoH/DoT and every server's and subscription's SNI and host are resolved
through one setting — today's «Download updates», renamed to fit (or a different shape, not yet decided).
nekobox has «resolve servers' and subscriptions' SNI once through the connection». Proposal to discuss:
one setting for the app's own traffic (subscriptions, geo files, resolvers' and servers' names) with the
path it takes — direct, or through a server — and the names resolved once per session along that path and
handed to the core as addresses (with the SNI kept), so nothing service-side asks the system resolver.

## How to see it

A WireGuard link on mihomo with a DoH resolver given by name; a server link by hostname; a subscription
refresh — each name's lookup path today.

## Notes

Needs: a name for the setting (copy), where the resolution runs (app or core; the core already resolves
server hosts for xray's `preResolveIPv4`), what «once» means across reconnects and roaming, and the design
of the setting and its sheet.

## Evidence

2026-11-16, the phone walk of core v0.2.19: on mihomo, a session with the server addressed by name
resolves the name plain to `1.1.1.1:53` over Wi-Fi from the app's uid. This happens in a burst at connect
and once a minute after that, and the log says `[DNS] resolve <server host> … from udp://1.1.1.1:53`. The
direct resolver the user set is not used.
