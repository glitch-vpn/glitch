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
