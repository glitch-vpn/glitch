# B-0026: Two rule-group columns nobody writes, and one the contract needs

Domain: data
Kind: decision
Weight: cosmetic
Found: 2026-08-17, backlog "dead columns"
Related: B-0003, B-0025
Milestone: B-0067 (M1)
Size: M

## What happens

`RuleGroups.dnsHosts` has no writer and no reader, and a provider cannot set hosts at all.
`RuleGroups.name` is read by nothing either — but the contract says a profile's `name` is the group
name the user sees (B-0025, 38g).

## What should happen

Drop `dnsHosts` with a migration and its test, as v10 or later: B-0003's bump to v9 landed without
it. Decide 38g first for `name`: dropping it commits to the opposite of the contract.

## Scope, 2026-10-20

With B-0025's 38g this is one card of B-0067. The v10 migration that drops `RuleGroups.dnsHosts` also
drops the subscription's `fallback-url` column (B-0025, 38l), so the schema moves once. `name` is read,
shown and is the key a later profile replaces by, once the person confirms the page wins.
