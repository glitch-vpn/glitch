# B-0249: A user keeps any number of rule groups of their own, and a routing link adds one by name

Domain: data, vpn, app-ui, copy, design
Kind: decision
Weight: blocks a release
Found: 2026-10-26, the person, reviewing AS9/AP8/AM11 (the routing-link merge drawer)
Related: B-0022, B-0198, B-0126, B-0114
Milestone: B-0070 (M4)

## What happens

A `routing/add` link is merged into the user's one own group through a table of conflicts the user
resolves row by row (`lib/data/sources/routing_merge_plan.dart`, the drawer AS9/AP8/AM11). The person
finds it hard to use: URLs shown cut off cannot be told apart, and resolving conflicts is a chore.

## What should happen

Decided by the person on 2026-10-26: no merge and no conflict resolution. A user has any number of rule
groups of their own, beside the providers' groups; each behaves as a provider's group does — it is
switched on or off and has its place in the order, and where two groups' rules overlap the higher one
wins. A routing link opens a drawer (sheet on the phone) that only asks for the new group's name, then
adds the link's rules, geo addresses, resolvers and domain strategy as that group, held to the same
address rules a link is held to today. The merge plan and its drawer are deleted in the same change;
B-0198's frames are replaced by the naming frames. Advanced routing (B-0126) lists every group in order.

## Notes

What a group's resolvers and domain strategy mean when several groups carry them is the same question
the providers' groups already answer (the highest included group that sets one wins); the card that
builds this states it in `docs/map/data.md` and `vpn.md`.

## Card
Goal: A user keeps any number of rule groups of their own; a routing link opens «Import routing profile»
asking only for the new group's name and adds the link as that group; the merge plan and its drawer are
gone.
Out of scope: advanced routing's ordered groups table (B-0126, M6) beyond what the routing card already
draws; reordering UI if the routing card has none today (then order is creation order, newest last, and
B-0126 draws reordering).
Domains: data — rule groups of the user's own: more than one row with no provider (`rule_groups`), each
with a name; a group created from a routing link holds the link's rules, geo addresses, resolvers and
domain strategy, held to the address rules a link is held to today (`linkResolvers`, the geo `https`
rule, `resolverAllowed(null, …)`); delete `lib/data/sources/routing_merge_plan.dart`, the merge failures
and everything only the merge used. vpn — `includedRuleGroups`/`RoutingRulesService.assemble` take every
included group in order; where two groups set resolvers or a domain strategy, the highest included
group that sets one wins, as for providers' groups. app-ui — the «Import routing profile» drawer/sheet
(AS9/AP8/AM11: Name field prefilled with the profile's name, a read-only summary — rule count, geo files
and DNS by host only — and Add; empty name: Add disabled; a name another group has: «A group with this
name exists» under the field); the routing settings list every own group (rename, delete, include).
Contract: none beyond today's.
Design: design/cross-platform/screens-add-config-more.jsx (RoutingImport), kit-settings.jsx routing
cards; the pages win.
Copy: new strings for the drawer (Name, the duplicate message) through the copywriter after the person's
approval; until then stop and report the missing keys.
Flows: `dart run tool/areas.dart --files <changed files>` names them.
Done when: schema steps run in order with a migration test (existing single own group kept, named as it
is today); tests for creating a group from a link, the address rules, the order and the precedence of
resolvers; widget tests for the drawer's states; `flutter analyze` clean; the whole suite green;
goldens drawn for AS9/AM11 and read.
Base: oss tip.

## Done

8c23ffc..ddcbef0: own rule groups (schema v16 `rule_groups.is_default`), a routing link becomes a named
group through «Import routing profile» (AS9/AP8/AM11), the routing card lists every own group with
Rename, Delete and the switch; the merge plan is gone. The security review's findings are fixed: the
default group, when included, always sets DNS and the domain strategy (a linked group's apply only above
it or with it switched off), an `app:` rule is decided by the highest group naming the app, and a link
cannot take the default group's title. Not reachable from a real link until B-0022; the delete dialog's
title waits on the person's copy (т34); the Name field keeps its autofocus (F6). Not walked live.

## Copy, 2026-10-26

Approved (т34): the delete dialog of a group of the user's own reads «Delete rule group?» / «Удалить
группу правил?», verb «Delete» / «Удалить», the group's name as its scope, no body.
Built in aebe1af (`settings.routing.deleteGroupTitle`, six locales).
