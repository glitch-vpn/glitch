# B-0454: A chain left out by a cap is said to be unsupported by the engine

Domain: data, app-ui, copy
Kind: decision
Weight: cosmetic
Found: 2026-11-14, the B-0452 agent, `lib/data/vpn/route_targets.dart` ~243
Related: B-0452

## What happens

A chain is `notCarried` when a hop's protocol cannot be chained by the engine, and also when the
engine's cap on chains (`maxChains`) or on servers is reached. Both show «Chain not supported by
$engine», which is untrue for the cap.

## What should happen

A decision for the person: give the cap its own reason (a distinct `RouteFault` and one string, e.g.
«Too many chains for $engine»), or keep the engine wording for both.

## How to see it

Build more chains than the engine's cap in one group's rules and read the extra chain's row.

## Evidence

The B-0452 agent's report.

## Notes

Telling the causes apart needs the fault carried from `route_targets.dart` to the row.

## Done

The person, 2026-11-14: keep the engine wording for both causes. Nothing changes; the card closes as decided.
