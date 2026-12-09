# B-0341: Routing groups say where they apply, and DNS is part of each group

Domain: design, data, vpn, app-ui, copy
Kind: idea
Weight: gets in the way
Found: 2026-11-05, the person, reviewing NP3 and NP6
Related: B-0314, B-0320, B-0340

## What happens

- Routing and DNS are two settings tabs over the same list of groups: NP6 repeats NP3's list with its
  own toggles and rule counts, so the user cannot tell whether a DNS toggle is the routing group's.
- A provider's group applies only on that provider's servers, but the list shows only an order and a
  toggle, which reads as if provider groups override each other and must be switched off by hand for
  every other provider. A provider group cannot be made to apply on every server.
- Which groups and whose DNS a connection uses is left for the user to work out from the order, the
  toggles and the rules of precedence.
- The user's own groups exist in the data (renamed, deleted, switched) but the interface has no way to
  create, rename or delete one; a group is born only from a routing link.
- A group's second line is a rule count, which says nothing about the group.

## What should happen

The person, 2026-11-05:

- **Applies to.** A provider's group carries «Applies to: <provider> servers | All servers», default
  the provider's servers; with All servers it acts as a group of the user's own. The toggle stays
  on/off for every group. Example — 1 the user's group, 2 Glitch VPN's on its servers, 3 NotAVPN's on
  all servers: on a server of the user's own 1 and 3 apply, on NotAVPN's 1 and 3, on Glitch VPN's 1, 2
  and 3. With Auto across providers only groups that apply to all servers are in.
- **Second line.** A group's second line says where it applies (the provider's servers, or all
  servers) instead of a rule count.
- **What applies to a server.** Not a setting and not a filter over the list: a distinct action under the
  groups, «See what applies to a server» (draft), opens a drawer (a sheet on the phone) that picks a
  server as Home does (Auto across providers included) and lists, read-only, the groups used in order,
  the DNS used and the group it comes from, and the resulting rules grouped by outcome (Block, Direct,
  Proxy) with the group each comes from, ending with the Catch All outcome. The person, 2026-11-05,
  after the first drawing put a «For server» selector over the screen.
- **Provider rules and DNS stay editable**, and the group says its changes are reset when the
  subscription updates.
- **DNS joins Routing.** The DNS tab and the phone's DNS screen go. Each group's DNS (servers through
  and bypassing the VPN, domain strategy; records only in the default group) is a section of the
  group, and follows the group's order and where it applies: the first group that applies and sets it
  wins. Settings that belong to no group — Catch All, FakeIp — sit at the top of the groups column, not in a
  group's column.
- **Standard.** Every provider group applies to its own servers only and the user's rules to all; the
  DNS server choice moves into Standard's Routing, since Standard shows no Connection tab.
- **A profile over http waits for a tap.** A routing profile that arrived on an http subscription is
  not applied until the user applies it from the provider's group (from B-0322, the person,
  2026-10-28), and the group shows how many entries its provider's profile left out (B-0312's count).
- **The phone's rules table.** Adding and editing a rule goes through a sheet with the rule's fields as a
  form; a tap on a rule opens its edit sheet; the inline input and inline edit go on the phone. The
  multi-select checkboxes show only after a long press on a rule (selection mode), not at rest. The
  person, 2026-11-05; the desktop table is unchanged. The sheet's outcome field is labelled «Action» /
  «Действие» (the person, 2026-11-05).
- **Own groups.** New group (empty, or imported from a file or link) under the list; a group of the
  user's own has ⋮ Rename, Export, Delete (an F13 confirmation, its rules go with it). The default
  group is neither renamed nor deleted; a provider's group is neither renamed nor deleted.

## Notes

The data and the engine change with it: today exactly one provider group is in — the connected
provider's (`docs/map/vpn.md`, *Both rule sets always reach the engine*; `includedRuleGroups`). A
stored «All servers» is ignored in Standard. B-0314 (the consent switch goes) and B-0320 (one ordered
list) are folded into this design. The pages first, then the copy, then data and vpn, then the app
with B-0340.

## Plan, data and vpn, 2026-11-05 (measured on oss at schema v24)

Schema v25. `rule_groups` gains `applies_to_all_servers` (bool, default false; only the user writes it,
`RuleRepository.setAppliesToAllServers`, refused on the user's own groups; no response writes it),
`position` (int; one ordered list replacing `app_settings.override_provider_rules`; a new group takes
max+1; `reorderGroups(List<int> ids)`; Standard's «Priority» is that write with the default group first or
last), `pending_profile` (text: the canonical JSON of a delivered `RuleGroupContent` after the drop and
dialable checks, with its own dropped count; an http profile waits here for the tap) and `profile_sha256`
(the digest of the last profile applied over https or by the tap). Per-group DNS uses the existing
`dns_servers`, `dns_direct_servers`, `domain_strategy`, `dns_hosts`; the default group's DNS moves out of
`app_settings` into its row; `dns_hosts` is written for the default group only.
`RuleGroupWithRules.leftOutEntries` = the parked profile's count when one waits, else the stored count.
`app_settings` gains `standard_dns` (textEnum `StandardDns {automatic, provider, cloudflare, quad9,
adguard, google, custom}`; Custom's text stays in the default group's `dns_servers`) and drops
`override_provider_rules`, `allow_provider_dns_settings` (B-0314), `dns_servers`, `dns_direct_servers`,
`dns_hosts`, `domain_strategy`; `catch_all` and `fake_ip` stay. B-0314 deletes the consent preference, its
setter, the `allowProviderDnsSettings` branch and the `spansProviders` DNS rule in
`RoutingRulesService.assemble`, and `includedRuleGroups` (replaced).

The http tap: in `SubscriptionRefresher._attachProfile`, when the origin's scheme is not https and the
digest differs from `profile_sha256`, `RuleRepository.parkProviderProfile` instead of
`replaceProviderGroup`; what is applied stays in force; keyed on the origin, not `heldToHttps`;
`applyPendingProfile(groupId)` writes exactly what was parked and records its digest. The per-app list
over http waits in the same JSON.

Contract, `lib/data/vpn/routing_plan.dart`:

    enum RoutingDepth { standard, advanced }
    sealed class ServerScope {}
    final class ProviderServers extends ServerScope { const ProviderServers(this.providerId); final int providerId; }
    final class EveryProviderServers extends ServerScope { const EveryProviderServers(); }
    List<RuleGroupWithRules> groupsInForce({required List<RuleGroupWithRules> groups, required ServerScope scope, required RoutingDepth depth});
    RoutingPlan planRouting({required List<RuleGroupWithRules> groups, required ServerScope scope, required RoutingDepth depth, required AppPreferences preferences, required VpnEngine engine});
    class RoutingPlan { List<RuleGroupWithRules> groups; PlannedDns dns; Map<RuleOutcome, List<PlannedRule>> rules; CatchAll catchAll; }
    class PlannedDns { List<String> servers; RuleGroupWithRules? serversFrom; List<String> directServers; RuleGroupWithRules? directServersFrom; String domainStrategy; RuleGroupWithRules? domainStrategyFrom; Map<String, List<String>> hosts; VpnDnsMode mode; }
    class PlannedRule { RoutingRule rule; RuleGroupWithRules from; }

In force: enabled, ordered by `position`; a user's group always applies; a provider's group applies on
its own provider's servers, or everywhere when set to all servers (Advanced only); under
`EveryProviderServers` only all-servers groups. DNS in Advanced is field by field (decided by the
coordinator: a profile that sets only a strategy must not blank the user's resolvers; the drawer names a
source per field): each of servers, direct servers and strategy from the first group in force that sets
it, after that group's own cleaning (fragment strip and `resolverAllowed(origin)` for any
`providerId != null` whatever it applies to; `linkResolvers` for a linked group; `supportsResolver` and
`domainStrategiesFor(engine)` for all); none set leaves the engine's default. Records come from the
default group only, while it is in force. Standard: servers follow `standard_dns` (Automatic none,
Provider the scope's provider group, a preset its address, Custom the default group's); direct servers
and strategy from the default group, the provider's first when Provider is chosen. Merged rules: the
first group's identical `matcherKey` wins; `process:` flat block > direct > proxy until B-0342; `app:` the
first rule naming the app.

Connect: `home_notifier._connect` builds the scope from the selection (`choosesEveryProvider` →
`EveryProviderServers`, else the server's or balancer's provider), `_prepareGeo` takes
`groupsInForce(...)`; `VpnService.connect` takes the in-force groups and the scope instead of
`ownRules`/`providerRules`/`spansProviders`, calls `planRouting` with the engine it settles on, then
`assemble(plan:, …)`; tiers are `plan.groups` in order; mihomo always gets an empty strategy. Android:
`_splitTunnel` over the groups in force; the on-list whitelist acts only for the scope's own provider's
group under `ProviderServers`.

Migration `upgrade-to-25`: positions keep today's order (override on: the user's groups, default first,
then providers by `sort_index`, id; off: providers first); the four DNS columns copied into the default
group; `standard_dns` set (consent on → provider; resolvers equal to a preset → that preset; others →
custom; none → automatic); the six settings columns dropped. Post-step `park-http-profiles`: provider
groups of `http://` subscriptions have their applied profile parked and cleared. Release notes say a
provider's DNS now applies without the consent switch.

A security reviewer measures, on the tiers the engine receives: a provider-scoped group never in force
on another provider's server or under Auto; no refresh-path write of `applies_to_all_servers`; fragment
strip and `resolverAllowed` keyed on `providerId`; parked JSON never in the tiers and applied exactly; a
304 or equal digest approving nothing new; an http `bypass` list; rule order identical across the
migration for both precedence values; Standard with a stored all-servers group; the default group
switched off drops its records.

Split: (1) schema v25 alone (`tables.dart`, `app_database.dart`, `drift_schemas/`,
`schema_versions.dart`, `test/data/db/`); then in parallel (2) data — `rule_repository.dart`,
`settings_repository.dart`, `rule_content.dart`, `subscription_refresher.dart`, tests, `data.md`; and
(3) vpn — `routing_plan.dart`, `routing_rules_service.dart`, `vpn_service.dart`, `home_notifier.dart`,
compile-only edits in `routing_card_body.dart`/`dns_card_body.dart`, tests,
`routing_page_conformance_test.dart`, `vpn.md`, `docs/map/README.md`.

## Card
Goal: Routing groups carry where they apply and their own DNS, in one ordered list, and the connect and the coming «What applies» drawer read one plan of what is in force — per *Plan, data and vpn* above.
Out of scope: the screens (B-0124, B-0126, B-0128, B-0129, B-0130 build on this); the published pages.
Domains: data, vpn.
Contract: schema v25 and `lib/data/vpn/routing_plan.dart`, as above. Step 1 lands alone; steps 2 and 3 build on it.
Design: none for this half. Copy: none.
Flows: from `dart run tool/areas.dart --files <changed>`; a live walk on the phone on both engines by the coordinator.
Done when: each step's tests pass (`flutter test test/data test/conformance`), `flutter analyze` clean, the migration validated to 25, docs/map updated, a security review with the measurements above.
Base: oss at aa3ee3e1

## Decision, 2026-11-11

The person decided that a provider's routing profile, per-app list and their withdrawal apply at once,
whatever the subscription's transport. The user consented when they added the subscription (the add flow
already warns about an http one), so everything that provider sends over it later comes with that consent,
removing its own rules included. There is no tap: `pending_profile` and `profile_sha256` are gone in schema
v31, which applies a profile parked in v25 to v30 exactly as parked.

## Decision, 2026-11-11 (later)

The person decided that a provider's new routing replaces the old one in its group (the profile's rules,
DNS, strategy, geo addresses and its per-app list) whether or not the user has switched the group off. The
group's on/off switch stays as the user set it and a delivery never writes it. `docs/map/data.md` says so.
