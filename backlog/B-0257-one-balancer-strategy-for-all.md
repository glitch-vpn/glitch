# B-0257: One balancer strategy for the whole app, not a menu on every Auto

Domain: app-ui, data, design
Kind: decision
Weight: gets in the way
Found: 2026-10-26, the person's answers (q21)
Related: B-0250, B-0117, B-0119, B-0059
Milestone: B-0072 (M6)

## What happens

Each Auto row carries its own strategy menu: a provider's Auto (K11), Auto across all providers (K10,
K12), stored per provider and once for all providers.

## What should happen

Decided by the person on 2026-10-26: there are two kinds of Auto only — across all providers, or within
one provider — and the balancer strategy is one setting for the whole app. The per-row strategy menus
go; the pages draw where the one setting lives (Settings, beside the engine control), and the stored
per-provider and all-providers strategies collapse into it with a migration.
