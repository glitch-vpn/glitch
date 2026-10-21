# B-0026: A provider's group is labelled with its profile's `name`

Domain: data
Kind: decision
Weight: cosmetic
Found: 2026-08-17, backlog "dead columns"
Related: B-0003, B-0025, B-0199
Milestone: B-0067 (M1)
Size: M

## What happens

`RuleGroups.dnsHosts` has no writer and no reader, and a provider cannot set hosts at all.
`RuleGroups.name` is read by nothing either — but the contract says a profile's `name` is the group
name the user sees (B-0025, 38g).

## What should happen

Answered by the person on 2026-10-21. `RuleGroups.dnsHosts` stays as it is, with no writer and no
reader; no migration drops it. A subscription carries one profile: its `name` is the label the user
sees on the provider's group, and any profile the subscription delivers later replaces it whatever its
name. `glitch-vpn/docs` drops `name` as the replacement key (B-0199).

## Scope, 2026-10-21

With B-0025's 38g this is one card of B-0067: `name` is read and shown on the provider's group. No
schema change; the v10 of B-0025's 38l is its own.

## Done

ced8119: A provider's group is labelled with its profile's `name`, falling back to the provider's name; a later profile replaces it whatever its name. `dnsHosts` stays.
