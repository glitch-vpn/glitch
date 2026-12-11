# B-0169: The app holds up at scale

Domain: data, app-ui, vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0702, B-0703, B-0704, B-0705, B-0706, B-0707, B-0708, B-0709, B-0710, B-0406, B-0545
Milestone: B-0077 (M12)
Depends on: B-0071
Size: S

## What happens

Nothing has measured large inputs on the rebuilt screens.

2026-12-11, the person: the interface does not cope with a subscription of many servers. Their example is a public
aggregator list of 4249 share links (1.1 MB: 4172 vless, 62 ss, 7 trojan, 7 hysteria2, 2 vmess), of which the parser
keeps 4183. Reading the code and measuring on a Linux container (Flutter 3.44.6, the CI's, desktop JIT) found the
causes below. None of them is a single slow call: the app does work proportional to every stored server on every
write to the store and on every rebuild of a list, on the UI isolate, and builds every row of several lists.

## What should happen

An 8 MB subscription, a thousand-server table and a long session's memory, measured on the phone and the
desktop. A ping, a star, an hourly refresh or a search keystroke costs work proportional to what changed or to
the rows in view, never to every stored server; Auto hands the core a pool of bounded size.

## How to see it

Add a subscription of a few thousand servers, let the ping of every server finish, then star a server, open the
provider's server list (K11), type a letter into the search (K10), open the advanced home's table (K12), connect
Auto. Each step freezes the interface, longer on a phone.

## Evidence

Measured 2026-12-11 on the container, warm JIT, with the 4249-link list (kept out of the repository: its links are
live credentials):

| Work | Time | When it runs |
|---|---|---|
| `parseConfigBlob` of the whole body | 350 ms | once per import or refresh, on a worker isolate: not a cause |
| `parseLink` over every stored link | 120 ms (250 ms cold) | at least twice on every write to `servers` |
| `mihomoProxyNames` over every stored server | 200 ms | on every write to `servers` |
| `mihomoPoolNames` over the same | 170 ms | on every write to `servers`, and at connect |
| `RecordRedactor` construction | 15–40 ms, plus a pattern of every host and ~5 600 names | on every write to `servers` |

Of 4183 names, 2216 are distinct: an aggregator repeats a remark many times, which is what makes the naming loop
quadratic. A phone runs these several times slower than this machine, and all of them run on the UI isolate.

### Why every write costs every server

The store is opened on the UI isolate (`lib/data/db/app_database.dart:1000`; the comment there sizes the workload
at "a few hundred rows" and explains why it is not on a background isolate). `ConfigRepository.watchProviders`
(`config_repository.dart:129`) is the join of providers and servers, every `raw_link` included, re-read after any
write to `servers` — a ping saved, a star, a learned country, a refresh. Drift emits once per transaction, so the
ping of every server costs one emission, but each emission runs all of this:

1. `configGroupsProvider` and `vpnStoredRecords` each subscribe to the join, so it is read twice
   (`data_providers.dart:79`, `:384`).
2. `_storedLinkChecks` (`data_providers.dart:475`) calls `linkCheckBatchesFor` (`active_connection.dart:220`),
   which parses every link. Its result is equal when only pings changed, so `linkVerdicts` does not ask the core
   again, but the parsing is paid before the comparison.
3. `autoLeftOut` and `groupAutoLeftOut` (`auto_left_out.dart:35`) call `connectPoolFor`, which parses every link
   again, then `narrowToEngine`. They are watched by K10 (`server_selection_panel.dart:337`, unconditionally), K12
   (`servers_table.dart:281`), Play Home (`play_home.dart:247`), the provider list (`provider_list_area.dart:64`) and
   the TV home (`tv/tv_home.dart:266`).
4. `vpnStoredRecords` calls `VpnService.rememberStored` (`vpn_service.dart:320`): `mihomoProxyNames` runs
   `_corePoolNames` (`session_records.dart:194`), whose `for (counter = 2; taken.contains(candidate); counter++)`
   is O(k²) for k servers sharing a remark, then `_rebuildRedactor` builds two alternation patterns of every stored
   host and proxy name (`record_redaction.dart:398`, `:425`).
5. `HomeController` re-reads the same join with `loadProviders()` on connect, ping, a selection that follows and
   restore (`home_notifier.dart:487, 549, 612, 703, 765, 909, 928, 961, 1028`).

### Lists that build every row

The phone's Play Home list, the provider list and the TV home are lazy slivers. These are not:

- K11, a group's servers (`server_selection_panel.dart:601`, `ServerChoiceBody`): a `Column` of one
  `ServerChoiceTile` per server inside `GlitchPanelContent`'s `body`, though the panel has a lazy
  `GlitchPanelContent.slivers` (`lib/core/ui/glitch_container_route.dart:42`). Each tile adds two
  `homeControllerProvider.select` listeners, so every `HomeState` change runs 2N selectors.
- K10's search across every provider (`server_selection_panel.dart:315`): a `Column` of every match; one letter
  matches nearly all.
- K12, the advanced home's table (`servers_table.dart:248`): `SingleChildScrollView` → `Column` → every row of every
  unfolded group. It is eager on purpose: B-0406 made it so for Tab and Shift+Tab, measured fine to a few hundred
  rows (1 000 rows: first build 3.1 s eager against 0.55 s lazy). Its State and each `_GroupTable` watch the whole
  `homeControllerProvider` (`:177`, `:480`), so a ping or a refresh rebuilds and re-sorts every row
  (`rankedMembers` at `:297`, `membersKeepingUnmarked` at `:165`). `_AutoLine` sorts every server to read the best
  ping (`:266`).
- The settings' server pickers (`lib/features/settings/presentation/server_pick_body.dart:64`, `:182`), used by
  route targets, Updates and what applies: every server, sorted by ping, on every build.
- The left-out line, expanded (`left_out_line.dart:143`): every left-out server in a `Column`.

Per row, in the lazy lists too: `ProviderServerRows.row` builds an owner map of every member for each row it
builds (`provider_servers.dart:655`); `ProtocolLine.build` parses the link twice (`protocol_line.dart:87`);
`serverMatchesQuery` splits the query with a new `RegExp` and builds a haystack per server per call
(`server_choice.dart:38`); `ServerGroup.servers` allocates a new list on every access (`server_group.dart:154`);
Play Home's `buildModel` re-sorts and re-ranks on every `HomeState` change (`provider_servers.dart:220`).

### Writes

A refresh writes each kept row with its own `UPDATE`, changed or not, deletes row by row with a selection check
each, and inserts one by one (`config_repository.dart:516`, `:547`); `addConfigs` uses `insertReturning` per row
(`:224`). All inside one transaction, but N statements on the UI isolate, every hour (`refresh_scheduler.dart:117`).

### Connect

Auto across every provider (the default selection) and a group's Auto hand the core every server of the pool:
`connectPoolFor` → `narrowToEngine` → all links joined (`home_notifier.dart:782`, `vpn_service.dart:624`). The core
gets a balancer of ~4 200 outbounds and probes them all. The person's decision is on B-0704.

### Beyond the servers' path: the UI isolate and lists built whole

2026-12-11, the person asked for the same sweep over the whole interface: what runs on the UI isolate and should
not, and which lists build every row. Two read-only sweeps of `lib/`, checked at the source for the items below.

Moving work to a worker is not free: the arguments are copied there and the result back, the store stays on the UI
isolate (`app_database.dart:1000`), and events from the core arrive there. So an item moves to a worker only where
the work is large and its input is plain data; elsewhere it is made to cost what changed.

| What | Where | Measured or read | Verdict | Card |
|---|---|---|---|---|
| Share of Logs or the Inspector redacts every line twice | `record_share.dart:41` → `RecordRedactor.text` | 2 × 2 000 lines: 432 ms with 4 183 servers, 238 ms with 10 | worker, and a cheaper match of hosts and names | B-0705 |
| The diagnostics report is encoded on every `bytes` read | `diagnostics_report.dart:92` | read | once, on a worker | B-0705 |
| The rule groups' seven-table join, re-run on any write to rules, groups, providers or subscriptions, scopes × rules × hops rows | `rule_repository.dart:977` | read | narrower queries; the store stays | B-0706 |
| Every rule-group emission settles every geo file, each reading all its tags and the join again; a rule write checks every tag | `geo_group_fetcher.dart:119`, `geo_pipeline.dart:272`, `geo_rule_validation.dart:83` | read | queries by tag, set-based updates | B-0706 |
| A log line or a connection copies the 2 000-entry list; `visible` lowercases every entry per read | `logs_controller.dart:146`, `inspector_recording.dart:138`, `inspector_controller.dart:64` | read | a ring buffer, one publish per frame, a memoised view; stays on the UI isolate | B-0707 |
| A geo file's bytes (≤ 150 MB) are captured into `Isolate.run` closures | `geo_pipeline.dart:616`, `:639`, `:696` | read | pass the path, as `reduceGeoFile` does | B-0708 |
| SHA-256 of a download per chunk; text decoded and measured before its worker | `geo_transport.dart:376`, `app_update_downloader.dart:148`, `received_document.dart:93`, `subscription_client.dart:64`, `payload_limit.dart:16` | read | on a worker, from bytes | B-0708 |
| Routing rules (thousands from a profile), the app picker (200–600 apps with icons), What applies, Standard routing's per-row scan of provider rules | `routing_rules_section.dart:494`, `app_picker_panel.dart:91`, `what_applies_panel.dart:343`, `standard_routing.dart:140` | read | lazy lists; per-row work once per build | B-0709 |
| The config editor lays out the whole text per keystroke; a QR is encoded two or three times per build | `config_editor_body.dart:19`, `glitch_qr_code.dart:30` | read | the caps the highlighting has; one encode per text | B-0710 |

Already lazy, checked: logs and the Inspector (`FollowingList`), licences, split tunnelling, the process picker,
notifications, diagnostics, the routing import preview, the record-share preview, the phone's Play Home, the
provider list, the country strip, and the TV's lists. Bounded and left as they are: hotspot devices (≤ 8), chain
hops, the wizard's 14 countries, settings choices. Not checked: the store's key derivation on first open
(`PRAGMA key` with a passphrase runs the cipher's key derivation on the UI isolate once per launch) — inferred, not
measured; to measure on the phone with the rest of this card.

## Notes

The servers' path is split into three cards, each a pull request of its own:

- B-0702 (`data`, `vpn`): a write to the store costs what changed. Taken first; the largest gain.
- B-0703 (`app-ui`): long lists build only the rows in view. Can run beside B-0702: it touches presentation only.
- B-0704 (`data`, `vpn`): Auto pools the 50 best servers. After B-0702, which changes the same file
  (`active_connection.dart`).

And, from the sweep of the whole interface (*Beyond the servers' path*), six more, each independent of the others:
B-0705 (sharing records), B-0706 (rule groups and geo), B-0707 (Logs and the Inspector), B-0708 (large payloads on
workers), B-0709 (routing lists), B-0710 (the config editor and QR codes).

Not covered by any of them, and still this card's: the store on the UI isolate (measure the join on 4 000 rows on
the phone once B-0702 has removed the double read; a card of its own if one read takes more than a frame); the ping
of every server, whose concurrency is the plugin's (measure the run over 4 000 links on the phone); the 8 MB
subscription and a long session's memory.
