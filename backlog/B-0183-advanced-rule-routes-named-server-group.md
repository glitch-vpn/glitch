# B-0183: An advanced rule routes to a named server or group, or through a chain

Domain: app-ui, vpn, data
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0181
Milestone: B-0072 (M6)
Depends on: B-0182, B-0177, B-0087, B-0126
Size: M

## What happens

The advanced rules table can only send a rule through the VPN, around it, or block it.

## What should happen

The outcome selector and rule row B-0182 draws, stored with the rule and passed to the core; a name that
no longer exists is marked on its row, as `routing.md` (B-0181) says.

## Card
Goal: In Advanced, a rule's Action can be a named server, a provider's group (its Auto) or a chain of 2–3 servers, picked in «Route to» (NP20–NP23, NM29–NM32); the connect sends them to the core as routes and targets; a missing target is marked on the row and blocks; What applies lists them under «Route to»; the Inspector's outbound names them (K24/K25) where the session reports it.
Out of scope: Standard (never shows named outcomes); the published `routing.md` (B-0181, with the release).
Domains: data (a rule's outcome stores a target by id: a user's server by `servers.id`, a group by `providers.id`, a provider profile's `proxy:<name>` by delivered name; a chain's hops — schema step v29), vpn (`routing_plan.dart` and `routing_rules_service.dart` build `VpnRoute`/`VpnRouteTargets`; ids as the core wants them `^[a-z0-9]{1,16}$`; `routeTargetsSupported()` checked before sending; a missing target sent as block at the same tier), app-ui (the Action field's fourth value, the Route to drawer/sheet, the chain editor, the row marks).
Contract: the plugin's API, pinned at v0.2.15: `VpnRoute`, `VpnRoutingTier.routes`, `VpnRouteServer`, `VpnRouteGroup`, `VpnRouteChain`, `VpnRouteTargets`, `VpnRouting.targets`, `GlitchVpnCore.routeTargetsSupported()`; refusals `INVALID_ROUTING`, `ROUTE_TARGETS_NOT_IN_BUILD`. B-0177's *Plan, 2026-10-28* gives the app's rules (A2 rename keeps the id, q56–q61).
Design: K16, K21, K24, K25; NP20–NP23, NM29–NM32, NP12/NM14 (Route to section); the pages win.
Copy: merged (`settings.routing.route.*`, `settings.routing.ruleOutcome.route`, `settings.routing.namedInTable`).
Flows: from `dart run tool/areas.dart --files <changed>`.
Done when: tests that a named server, a group and a chain reach `VpnRouting` as the core expects on each engine, a missing target goes as block and is marked, an older core refuses nothing silently; migration validated to 29; drawn on each shell and the phone, goldens looked at; analyze clean; areas' tests green; a walk on d3c7fce1 routing one site to a named server and seeing it exit there.
Base: oss at 5d0bf71b
