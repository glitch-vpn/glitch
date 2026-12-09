# B-0471: A server can be a favourite on every platform

Domain: data, app-ui, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-11-16, the person's review of the TV design (B-0469)
Related: B-0469, B-0472

## What happens

There are no favourite servers. The TV design draws a Favourites group, but the phone and the desktop
have none, so nothing could fill it.

## What should happen

A server can be marked a favourite, from its row, in one step, on the phone, the desktop and the TV.
Favourites form a group at the top of server selection (the TV's is drawn in flow T). A favourite
survives a subscription refresh for as long as the server is still in it.

## Notes

The TV draws the mark as an `icon-btn` in the server row (B-0469, review item 9). The phone and the
desktop need frames on the pages first.

## Card
Goal: A server can be marked a favourite and unmarked in one step, and the app knows its favourites as a
group: a contract the TV, the tablet, the phone and the desktop build their ★ and their Favourites group on.
Out of scope: the UI of any shell (B-0469, B-0478, and the phone and desktop rows later). This card is the
data and the provider.
Domains: data. The store holds a favourite for a server. A favourite survives a subscription refresh while
the server is still in it, so it is keyed by what identifies a server across refreshes, not by a row id
that a refresh renews. A Riverpod provider gives the favourites and a toggle.
Contract: the provider and the toggle, named for the domain. The coordinator sends the merged commit to
the UI builders.
Design: K33 (TV row ★, Favourites tile), K36 (tablet), TB6 menu. Favourites is a group listed after Auto.
Copy: none (the strings are in, 53e8294f).
Flows: none; the UI cards walk it.
Done when:
- a Drift schema step with `schemaVersion` bumped and the schema artefacts generated (CLAUDE.md, *A build
  does not run what it did not generate*);
- migration tests from the previous version;
- tests that a favourite survives a refresh that keeps the server, and goes with a refresh that drops it;
- `flutter analyze` is clean, and the data tests that `tool/areas.dart` names pass.
Base: oss at de6680eb.

## Phone and desktop drawn, 2026-11-17

892f2f7d..51a05fa7, with B-0472's «Check ping»:
- F1's two-position icon button (☆/★) and F18's «Server options» menu;
- K10–K12 with the Favourites group after Auto;
- flow S steps 16–20: SS9–SS13, SP1 and SP7–SP10, SM14–SM18.

How each surface carries it:
- **Phone:** a ★ on every row, and a provider's server opens its options by a long press.
- **Desktop:** the ★ and ⋮ show under the pointer and in focus, and a favourite's ★ stays at rest.
- **Unmarking the last favourite** keeps the row until the list is left.
- **«No favourites»** keeps the group, inert.
- **«Check ping»** loads in the row's ping slot without re-sorting.

For the person: SM10's Auto caption is cut once own servers' rows reserve the ★ and ⋮. Either the cut
stands, or the phone opens own servers' options by a long press too, as it does for a provider's
servers and as the tablet does.

## Card (code, phone and desktop, with B-0472)
Goal: On the phone and the desktop a server is starred and unstarred from its row in one step, its options
say the same in words and carry «Check ping», and Favourites is a group after Auto.
Out of scope: the TV (done in B-0469's slice 2) and the tablet (B-0478). Whether own servers' ⋮ on the
phone gives way to a long press (SM10's cut caption) waits on the person: build the pages as drawn.
Domains: app-ui (the kit's two-position icon button and the server options menu; K10, K11 and K12),
copy (visible labels for the menu).
Contract: `favouriteServersProvider` and its toggle (`lib/data/data_providers.dart`), as merged; the
one-server ping the TV calls (`tv_home.dart`, `_pingServer`).
Design: F1 `IconBtnToggle` (☆ `star_outline` off in `muted-fg`, `fg` when the row is lit or under
pointer or focus; ★ `star` on in `fg`; no toast), F18 `serverMenu` (Add to / Remove from favourites,
Check ping, then an own server's Rename and Share; opened by ⋮, a long press on the phone, a right click
on the desktop, 4 under the row, right-aligned). K10: the Favourites row after Auto, never selected, not in
Route to or Download updates. K11: ★ on every row; a provider's server opens its options by a long
press; unstarring the last favourite keeps the row until the list is left; «No favourites» keeps the
group, inert. K12: server column 208, an actions cell of 64 (★ 24, gap 8, ⋮ 32), 648 in all, rename
span 536; ★ and ⋮ show under the pointer and in focus, a favourite's ★ at rest; the Favourites group has
no reset, chip or ⋮, its `pulse` is Ping all. «Check ping» loads the 3-bar loader in the row's ping slot
without re-sorting. Flow S steps 16–20 (SS9–SS13, SP1, SP7–SP10, SM14–SM18). The digest is 6f3eac8a;
the pages win where they disagree.
Copy: visible labels for the menu's three items; the `accessibility.*` keys stay the ★'s screen-reader
labels.
Runs: copy first; then the desktop with the kit's two pieces (K12); then the phone (K10, K11) on the
merged kit.
Flows: on Windows, star and unstar from a row and from the menu, Check ping, the Favourites group;
on the phone the same by tap and long press.
Done when: goldens of the frames each run draws in the four themes; widget tests of starring from the
row and the menu, the last unstar, «No favourites» and one-server ping; `flutter analyze` clean; the tests
`tool/areas.dart` names pass; the style-reviewer run.
Base: oss at 6f3eac8a.

For the design: «Check ping» names one server's ping in the menu and Ping all in K12's provider group
tooltip, while Favourites' group says «Ping all» (the digest sync, 6f3eac8a).

## Decided, 2026-11-17

The person: on the phone, own servers' rows carry no ⋮; their options open by a long press, as a
provider's servers' do, so SM10's caption is not cut. The desktop keeps its ⋮. The pages change first;
the phone run builds on them.

For the design (the digest sync, 42819e37): K11's rule on a choice that is not Home (Route to, K16)
still gives an own server «⋮ с опциями своих конфигов», and the comment above `ROW_ACTION_GAP` still
speaks of the Auto row's empty slot; F18 for a server lists Rename and Share, while the app keeps Delete
last in an own server's menu.

## Desktop merged, 2026-11-17

fc7d539b: F1's two-position icon button (`GlitchButton.toggle`, the TV's ★ uses it), F18's server menu
(`serverMenu`: the favourite in words, Check ping, an own server's Rename, Share and Delete) opened by ⋮
or a right click, and K12's actions cell, one-server ping in the row's slot without re-sorting, and the
Favourites group after Auto. One-server ping is shared with the TV (`measureServerPing`). The whole suite
passed after the merge (5364, 1 skipped).

For the phone run, from the style review: a secondary tap through `GlitchSurface` rather than a
`GestureDetector` around it; `GlitchButton.toggle` taking its two glyphs or named for the star;
`_GroupHeader`'s flags paired with nullable callbacks; `_pingingFavourites` copied in the table and the
TV home; the two new patterns (a menu opened from code, controls hidden but focusable) in
`docs/code-style.md`. Every server line is now three Tab stops, so the tab-order test of a large table
takes about three minutes.

- Cost: copy, copywriter (Sonnet, medium), about 67k tokens, 8 calls, 2 minutes; desktop, fullstack
  (Sonnet), about 506k, 204 calls, 48 minutes over two rounds; the phone design round, designer (Opus),
  about 280k, 61 calls, 6 minutes; the digest syncs, about 88k and 99k.

## Phone merged, 2026-11-17

059bbda1: K10's Favourites row after Auto and its list (favourites of every provider by ping, «Ping all»,
an unstarred row kept until the list is left), K11's rows with the ★ alone and every server's options by
a long press, Check ping in the row's slot; the simple desktop's drawer keeps the desktop's row (★ and ⋮
under the pointer and in focus, options by ⋮ or a right click), from one `ServerRowActions` the K12 table
shares. `GlitchSurface` takes the secondary tap and the long press; one `FavouriteToggle`; one
`FavouritesPing`; `docs/code-style.md` §3.17 and §3.18 for a menu opened from code and controls hidden
but focusable. 64 goldens redrawn or added, each read. The whole suite passed after the merge (5457, 1
skipped).

Left, from the style review: the kept-unstarred set written twice (the table and the Favourites body);
the TV's ★ passing its glyph pair itself; `GlitchSurface.held`, the `FavouritesPing` mixin and
`showPanelOverHost(settle:)` not yet in the guide.

- Cost: fullstack (Sonnet), about 523k tokens, 237 tool calls, 67 minutes over two rounds.

## Walked on the phone and Windows, 2026-11-17

qa, 0ce6fef1: the phone (MIUI, the old package with its configs) and Windows unelevated, simple and
advanced. Passed: the Favourites row or group after Auto and «No favourites»; star and unstar from a row
and from the menu; the last unstar keeps the rows until the list is left; Ping all; the options by a long
press (phone) and by ⋮ and a right click (Windows), own servers with Rename, Share and Delete; neither
selects the row; Auto's caption whole; one-server ping holds the order in the K12 table. Delete was not
pressed.

Failed, for a fix run:
1. Check ping re-sorts the list on the phone (a provider's K11 list) and in the simple drawer: a server
   whose new ping crosses a neighbour's moves, against flow S step 18 («not re-sorted, during or after»).
   The K12 table holds the order.
2. In the K12 table the ⋮ opens the server menu from the ⋮ rightwards, past the table's edge over the
   right panel; the right click and the drawer's ⋮ right-align it under the row.
3. Unconfirmed: on the phone a menu opened on a row near the sheet's foot draws over the system
   navigation bar.

- Cost: qa (Opus, medium).

## Fixes walked, 2026-11-17

qa, 2c09f72a: on the phone Check ping holds the order (76 ms crossing two neighbours, the row stayed),
and a long-press menu on the last row stays above the navigation bar; on Windows the K12 ⋮ opens under
the row with its right edge on the ⋮. Passed.

The person, 2026-11-17: asked where Favourites' Auto is, and why Favourites pings one server after
another. The pages had left Auto out («favourites are not a pool», the designer's call); a design round
adds it. Ping all on Favourites becomes one run over the favourites' links, as a provider's is.

## Decided: Favourites is a group, 2026-11-17

The person: «это же должен был бы быть единый механизм. Избранное разве не ведет себя просто как
группа?» Favourites is a group in the same projection as the providers' groups, built from the starred
servers of every provider, and takes everything a group has: the list by ping, Ping all in one run, its
Auto (the pool of its servers, as the global Auto pools every provider), the held order, the choice. What
differs is parameters of the group, not code of its own: no subscription refresh or details, the provider
on each row's second line, no rename or delete of the group, not offered in Route to or Download updates.
The separate paths built so far (`FavouritesChoiceBody`, the group head's flags, `FavouritesPing`, a ping
of its own) go when the group lands: a data contract first, then the UI on it.
The person, the same day: the pages' Favourites looks right; only its Auto is missing. The group is the
code's model, not a redraw.

## How the group is modelled, 2026-11-17

The person asked whether to normalise the groups' storage or add single-table inheritance. The store is
already normalised: `Providers` are the groups («Мои серверы» among them), `Subscriptions` extends a
subscription's group one to one, and each server belongs to one provider; a favourite is a mark on the
server, keyed to survive a refresh. A stored Favourites group would hold a copy of that membership to
keep in step on every refresh, rename and delete, so the store stays as it is. The one type is in the
domain: a sealed `ServerGroup` (a provider's group, Favourites) that the UI reads, with what every group
has (key, title, servers, the Auto pool, the links Ping all sends, the held order, the choice's key) and
per-variant parameters (a subscription or none, the provider on each row, renamable, offered as a rule
target). The choice gains «a group's Auto» by its key, of which Favourites' Auto is one case. A stored
`groups` table with many-to-many membership waits for user-made groups, where Favourites would be a
built-in one.

The person, the same day: own servers are not a provider — they have no subscription; and the change
expected after the release is user-made groups that, as Favourites does, take servers from several
providers by reference (a «Gemini» group of the servers Gemini works through). So `ServerGroup` has two
variants by ownership: a `SourceGroup` owns its servers (a provider's subscription, or the user's own
servers with none), a `CollectionGroup` references servers of source groups by the key that survives a
refresh (Favourites, built in; later the user's). A collection's membership is read through one
interface, not the favourite mark directly, so user collections later add `collections` and
`collection_members` tables and move the mark into the built-in Favourites in one schema step. A
group's Auto is chosen by the group's key. Filed: B-0501.

Corrected by the person, the same day: a group can hold servers by reference and servers of its own at
once, so ownership is a property of each member, not of the group. One `ServerGroup` type: a key, a
title, a kind that sets its parameters (a subscription's group, a user's group, the built-in
Favourites), and members, each either its own server (pasted into it, or synced from its subscription)
or a reference to a server another group owns, held by the server's refresh-proof key and gone when the
owner drops the server. A provider's group holds only its own; «Мои серверы» is a user's group holding,
for now, only its own; Favourites holds only references and cannot be renamed or deleted; a later
«Gemini» holds both. Everything a group does reads its members alike; a referenced member's row names
its owner. The `Providers` table already is the groups' table for owned servers; references are only
Favourites' mark today, and user groups add `group_members(group_id, server_key)` with the mark moved
into it. This replaces the source/collection split above.

## Favourites' Auto drawn, 2026-11-17

21bb405b..d8c11c81: K10's Favourites row is selectable and selected while its Auto is the choice; the
opened list starts with «Least ping across Favourites»; K12's Favourites head carries the Automatic chip
(the table chooses a group's Auto by its chip); the TV and the tablet pin Auto under the Favourites head;
flow S step 21 (SS14, SP11, SM19, SM20). Home under it reads as under a provider's Auto: the node the core
named, `vpn_lock` and «Favourites». A server picked from Favourites selects its own provider's row.
Removing the last star while Favourites' Auto is the choice makes that server the choice, with no
reconnect. Links the engine leaves out get the left-out line, as under Auto across all.

- Cost: designer (Opus), about 359k tokens, 99 calls, 11 minutes.

## Card (code: groups, contract first)
Goal: One group type the app reads for every group of servers, with members that are the group's own
servers or references to servers another group owns; Favourites is a group of references and has its
Auto, chosen as a provider's Auto is.
Out of scope: user-made groups (B-0501); any change to how a server or a subscription is stored.
Domains: data (the contract: the group type, its members, the group key, the choice of a group's Auto, its
persistence), vpn (the session's balancer pool from a group's members, as for a provider and for Auto
across all).
Contract: the existing mechanism is the provider's group (`ProviderWithServers`,
`lib/data/repositories/config_repository.dart`) and its Auto (`SelectedBalancer(providerId)`,
`lib/data/repositories/server_selection.dart`); Favourites is the same group with references for members.
- `ServerGroup`: a key (a provider's id, or Favourites), a title, a kind that sets its parameters (a
  subscription's, a user's — «Мои серверы» —, the built-in Favourites), its members.
- A member is its own server or a reference to a server another group owns, with that owner; Favourites'
  members are references, from the server's favourite mark, read through one membership interface.
- `SelectedBalancer` takes a group key; Favourites' Auto is `SelectedBalancer(favourites)`. Stored and
  restored as a provider's Auto is; with no favourites it falls back as the pages say.
- The session's pool for a group's Auto is its members' links, as for a provider and for Auto across all.
- One provider replaces `configGroupsProvider`'s and `favouriteServersProvider`'s separate views for the
  UI: the groups in order (Auto across all is not a group), Favourites after it.
Design: flow S steps 16–21, K10–K12, K33, K36 (digest after the sync of d8c11c81).
Copy: none.
Flows: the UI run walks them.
Done when: the contract with tests (a group's members, Favourites' references following the marks and a
refresh, the choice of Favourites' Auto stored and restored, the session's pool from Favourites'
members); a schema step only if the choice's storage needs one, with migration tests; every existing
caller of `SelectedBalancer` and `ProviderWithServers` compiles on the contract (the UI may still read its
old views until the UI run); `flutter analyze` clean; the data and vpn tests `tool/areas.dart` names pass.
Base: oss at d8c11c81.
Then: the UI run moves every surface onto `ServerGroup` and deletes `FavouritesChoiceBody`, the group
head's flags, `FavouritesPing` and the separate held order and ping.

## Decided on Favourites' Auto, 2026-11-17

The person, on the designer's four decisions:
1. K12 chooses Favourites' Auto by its Automatic chip, as a provider group's: yes.
2. No: a server picked from Favourites keeps Favourites highlighted. Highlighting a row the user did not
   choose is bad UX. The choice of one server carries the group it was picked from.
3. With Favourites' Auto connected and every favourite removed while the tunnel is up, the engine keeps
   the servers it was given; once the session ends, the choice falls back to Auto across all servers.
4. Home under Favourites' Auto: the person looks at the frames (SM19, SM20, SS14, SP11) before deciding.

## Contract merged, 2026-11-17

41779fdc: `ServerGroup` (`lib/data/repositories/server_group.dart`) with `GroupKey` (a provider's id or
Favourites), `ServerGroupKind` (subscription, user, Favourites) and its parameters, members that are a
group's own servers or references (`OwnMember`, `ReferencedMember`, read through `ReferenceMembership`);
`serverGroupsProvider` lists Favourites first, always, then the providers' groups. The choice:
`SelectedBalancer(GroupKey)`, `SelectedServer(serverId, pickedFrom:)`, schema 37 with two flags beside
the provider column, every existing choice restored as before. Favourites' Auto pools the starred servers
across providers with the engine's narrowing; it keeps its choice and pool while a session is live and
falls back to Auto across all once none is; a picked favourite that loses its star is picked from its
provider at once; the same server picked from another group does not reconnect (`sameSessionAs`).
Writes announce their selection moves in their own zone. Three review rounds (Opus), the last clean.

- Cost: domain-dev (Sonnet) about 286k over two rounds, a second domain-dev (Sonnet, high) about 114k;
  reviews (Opus) about 230k (xhigh) and 193k.

## Card (code: the UI on groups)
Goal: Every shell reads groups from `serverGroupsProvider`, Favourites has its Auto as the pages draw it,
and a server picked from Favourites keeps Favourites highlighted.
Out of scope: user-made groups (B-0501).
Domains: app-ui.
Contract: `ServerGroup` and the choice as merged (41779fdc). A body, a head, a ping and a held order
serve every group; what differs is the group's parameters (`hasSubscription`, `namesOwnerOnRows`,
`isRenamable`, `isOfferedAsRouteTarget`). No second path for Favourites.
Design: flow S steps 16–22 (SS9–SS15, SP1–SP12, SM14–SM22), K10–K12, K33, K36; the digest at 7c96fdf0.
Copy: none expected.
Runs, one per surface:
1. The phone and the desktop drawer (the shared choice bodies, K10, K11): one group body for a
   provider and Favourites; `FavouritesChoiceBody` goes; the Favourites row selectable for its Auto and
   highlighted for a server picked from it; Favourites' Auto row; Home under Favourites' Auto (SM19);
   the settings panels that only compiled (`what_applies_panel`, `route_target_panel`, `updates_panel`,
   diagnostics' provider choice) behave for Favourites as the pages say.
2. The K12 table: Favourites' head with its Automatic chip, a line picked in Favourites selected only
   there (SP11, SP12); the group head's flags become the group's parameters.
3. The TV (K33, flow T): Favourites' Auto pinned under its head, the tile's check for both choices.
Flows: on the phone and Windows, choose Favourites' Auto, connect, see Home; pick a server from
Favourites and see Favourites highlighted; unstar while connected; on the stick the same with the remote.
Done when: per run, the frames' goldens in the themes their files draw, read; widget tests of the choice
and the highlight; `flutter analyze` clean; the areas' tests; the style-reviewer run.
Base: oss at 41779fdc.

## UI run 1 merged, 2026-11-17

c4d01f68: one `ServerChoiceBody(group:)` for a provider and Favourites (`FavouritesChoiceBody` gone); one
ping path, `HomeController.measureGroupPings(GroupKey)` with `HomeState.pinging` keyed by group; one Auto
row; Favourites' Auto chosen by `selectGroupAuto(GroupKey)`, with its left-out line; the row and the
server marked only in the list the pick came from; Home under Favourites' Auto; what applies reads any
group's Auto. What differs is asked of the group's kind. The whole suite passed after the merge (5560, 1
skipped). Left for runs 2 and 3: `selectBalancer(int)` and `HomeState.selectedBalancerProviderId`, and
`favouriteServersProvider` read by the table and the TV; `ProviderChoiceBody` walks
`providersByLastUseProvider` beside `serverGroupsProvider`.

- Cost: fullstack (Sonnet), about 497k tokens, 189 calls, 59 minutes over two rounds.

## UI runs 2 and 3 merged, 2026-11-17

e9e1a8ff: the K12 table draws every group with one `_GroupTable` and `_ServerRow`; Favourites' head
carries the Automatic chip (SP11), a line picked in Favourites is selected only there (SP12); one rank
step (`HeldServerOrder.rankedMembers`) for the table and the panel. 28807752: the TV's shelf tiles are the
groups (keyed by `GroupKey`), one list for any group, Favourites' Auto pinned under its head (TV14),
Favourites ranked by ping. The whole suite passed after both (5574, 1 skipped).

- Cost: table, fullstack (Sonnet), about 346k tokens, 70 calls, 21 minutes; TV, about 349k, 72 calls,
  14 minutes.

## Card (code: the last paths)
Goal: Nothing reads the provider-only choice any more, and every shell says the same about Favourites'
Auto.
Domains: app-ui, data.
Contract: the group contract as merged.
Done when:
- `HomeController.selectBalancer(int)`, `HomeState.selectedBalancerProviderId` and `selectionIn`'s use of
  it are gone; `live_node.dart`, `home_shell.dart`, `home_screen.dart`, `advanced_home.dart`,
  `subscription_status.dart`, `tv_hero.dart` read the group-aware state (`selectedGroupAuto`,
  `choiceIsIn`, `pickedFromOf`); the TV's hero under Favourites' Auto names «Favourites» with `vpn_lock`
  as SM19 does on the phone;
- `ProviderChoiceBody` reads its groups from `serverGroupsProvider` only (the providers' last-use order
  as a parameter of that list, not a second source);
- `favouriteServersProvider`, `isFavouriteServerProvider` and `configGroupsProvider`'s UI readers gone
  where `serverGroupsProvider` serves;
- one rule for the left-out line under a group's Auto on every shell (flow S step 21: the same line as
  under Auto across all, shown when that group's Auto is the choice and its pool is narrowed);
- the tests and goldens that move, read; `flutter analyze` clean; the areas' tests; the style-reviewer.
Base: oss at e9e1a8ff.

## Last paths merged and walked, 2026-11-17

5064cc1b: `selectBalancer(int)`, `HomeState.selectedBalancerProviderId`, `providersByLastUseProvider`,
`favouriteServersProvider` and `isFavouriteServerProvider` gone; every home surface reads
`serverGroupsProvider` (the last-use order a parameter of it); the TV hero names «Favourites» under its
Auto; one rule for the left-out line. 29c1addb: three generated files brought in line. The whole suite
passed (5577, 1 skipped).

qa on Windows (unelevated), the phone and the stick: passed — Favourites first with its count, its Auto
heading the opened list (the caption follows the engine's strategy: «Резервный: Избранное» under
Fallback), choosing it highlights Favourites and Home names «Favourites» with `vpn_lock`; connected on it,
the session runs on a starred server; a server picked from Favourites keeps Favourites highlighted, the
same server under its provider highlights the provider with no reconnect; every star removed while
connected keeps the session, and disconnecting falls back to Auto across all; Ping all in one run. Not
run: connecting on Windows (no administrator); Favourites' Auto on the stick (one server; a group's Auto
needs two). Found and in a fix run: the empty TV tile reads «0 servers»; the table's held line shows its
outline star only under the pointer. For the design: with Favourites' Auto in force and every star
removed during a live session, the opened list has no Auto row though the choice is still Favourites'
Auto — the pages draw no such state.

- Cost: the last-paths run, fullstack (Sonnet), about 225k tokens, 104 calls, 25 minutes; qa (Opus,
  medium) about 268k, 175 calls, 25 minutes.

## Done, 2026-11-17

A server is a favourite on every platform, from its row in one step, and Favourites is a group like any
other: first after Auto, its list by ping, Ping all in one run, its Auto, a held order, the choice — one
`ServerGroup` with own and referenced members, one body, head, ping and held order on every shell.
Commits: 892f2f7d..51a05fa7 (design), fc7d539b (desktop), 059bbda1 (phone), 2c09f72a (fixes), 41779fdc
(the group contract), c4d01f68, e9e1a8ff, 28807752, 5064cc1b (the UI on groups), 29c1addb, 421135bf. The
whole suite passed at the end (5580, 1 skipped); walked on Windows, the phone and the stick.

Open after it: B-0501 (the user's own groups, after the release); for the design, the opened Favourites
with no member while its Auto still runs a live session.
