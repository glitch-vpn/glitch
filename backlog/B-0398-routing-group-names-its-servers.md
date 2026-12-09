# B-0398: A routing group shows, and a user's group chooses, the servers it applies to

Domain: data, vpn, app-ui, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-11-13, the person
Related: B-0395
Milestone: B-0401 (M9)

## What happens

Which servers a routing group applies to is decided by the code and drawn nowhere: a provider's group on
its own provider's servers (and, in Advanced, on every server when the user set `applies_to_all_servers`),
a group of the user's own on every server (`groupsInForce`, `lib/data/vpn/routing_plan.dart`;
`docs/map/vpn.md`, *Both rule sets always reach the engine*).

## What should happen

The person, 2026-11-13:

- Every routing group shows the server groups it applies to.
- A provider's group applies to its own provider's servers only, shown as a locked field. The Advanced
  «all servers» switch for a provider's group (`applies_to_all_servers`) goes; a group that had it set
  applies to its own provider's servers again after the update.
- A group of the user's own applies to «All servers» (the default, as today) or to any set of server
  groups — the user's own servers and any of the providers — chosen with checkboxes.
- Creating a routing group offers «Copy rules from another group», so a user can start their own group
  from a provider's routes and point it at whatever servers they want.

## How to see it

Settings → Routing, a provider's group and a group of the user's own, in Standard and in Advanced.

## Evidence

`rule_groups.applies_to_all_servers` (`docs/map/data.md`); `groupsInForce` in `routing_plan.dart`.

## Notes

The design draws it first, on K16's Advanced «Applies to» (locked for a provider's group, the server-group
choice for the user's own, «Copy rules from another group» in New group), then the copy.

## Decision

The person, 2026-11-14: the field is Advanced's only, and what it holds stays in force in Standard, where it is
not drawn: a user's group applies to its set there too, an empty one included. A
user's group whose chosen provider is deleted loses it from its set, and a group left with no server group
applies nowhere and says so on its head — never widened to all servers. «Copy rules from another group» is
a one-time copy: the new group is the user's and does not follow the provider's later updates.

## Done

39527ac3..d2ca0f29 on oss: `rule_group_scopes` and the `scoped_to_server_groups` flag (schema 34, the provider's
all-servers switch dropped); `groupsInForce` reads a user's set on every session, Standard included; deleting a
provider leaves its sets by cascade and an empty set applies nowhere; «Copy rules from another group» is a
one-time copy of the rules; K16/K21's «Applies to» with the locked field and the checkboxes, each tap a toggle.
A separate review found a chain's hops doubled in a group of several server groups, the What-applies pool and
geo resolution dropping the set; all fixed with tests first.
