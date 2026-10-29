# B-0021: A rule the engine does not honour looks like any other rule

Domain: app-ui, vpn
Kind: defect
Weight: gets in the way
Found: 2026-08-10, a security review; the answer settled 2026-10-20
Related: B-0005
Milestone: B-0072 (M6)
Depends on: B-0124, B-0126
Size: S

## What happens

On an awg server every tier rule — domain, geo, keyword — is ignored by the core, and a `process:` rule
does nothing on Android, yet the routing screen draws them as ordinary active rules.
`RoutingRulesService.assemble` already reports per-rule support (`ruleSupport`); no screen reads it. The
traffic stays in the tunnel, so it over-tunnels rather than leaks, but the user is shown a rule as
applied that is not.

## What should happen

The approved settings model shows an engine's limits on the affected row, read from `ruleSupport`. The
screen never decides support itself. This replaces the 10 Aug 2026 answer, a warning in the engine
setting with no per-rule mark.

## How to see it

Pin awg, add a `domain:` rule, open Routing.

Also to draw (2026-10-29): a user rule left out of a session because its geo file is unavailable (B-0318) reaches `ruleSupport` with its own reason; the row marks it.
