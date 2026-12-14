# B-0702: A write to the store costs what changed, not every stored server

Domain: data, vpn
Kind: defect
Weight: blocks a release
Found: 2026-12-11, the person, with a subscription of 4249 servers; B-0169's analysis
Related: B-0169, B-0703, B-0704

## What happens

With a few thousand servers stored, every ping saved, star, learned country or refresh freezes the interface: each
write to `servers` re-reads the whole join, parses every stored link at least twice, and rebuilds every proxy name
and the redactor's patterns, all on the UI isolate. Measured on 4183 servers: 120 ms per parse of every link,
200 ms `mihomoProxyNames`, 170 ms `mihomoPoolNames`, per write (B-0169, *Evidence*, *Why every write costs every
server*).

## What should happen

A write that changes only pings, stars, names shown or folds parses no link and builds no name or pattern; a write
that changes the links does that work once, in time linear in the servers. A refresh writes in batches.

## Card

Goal: starring a server, saving pings or refreshing a subscription of thousands of servers does not freeze the app.
Out of scope: moving the store off the UI isolate (the reason it is on it is at `app_database.dart:1000`; B-0169
keeps the measurement); the lists themselves (B-0703); the size of Auto's pool (B-0704); the plugin's ping.
Domains:
- data — 1. One parse per distinct link: `connectPoolFor` and `linkCheckBatchesFor` (`active_connection.dart:112`,
  `:220`) take a link's parse from a cache keyed by the exact `rawLink`, identical in result to `parseLink`, holding
  only links that are stored (entries whose link left the store drop at the next emission). 2. The derived providers
  depend on the links, not on the rows: a provider of the stored links alone — per provider its id, fingerprint and
  links in order, with value equality — is what `_storedLinkChecks` (`data_providers.dart:475`) and `_leftOut`
  (`auto_left_out.dart:71`) watch, so a ping or a star does not recompute them. `serversLeftOutOfAuto` returns rows
  sorted by ping: settle the left-out ids from the links, then map them to the current rows, so the sort is over the
  left-out few. The same holds for `ruleSupport` (`lib/features/settings/application/rule_support.dart:19`), which
  runs `sessionPoolFor` and `RoutingRulesService.assemble` for every rule group on each emission, and for What applies
  (`what_applies_panel.dart:169`), which runs `sessionPoolFor` and `planRouting` in its build. 3. `vpnStoredRecords` (`data_providers.dart:76`) calls `rememberStored` only when the hosts, names or
  links it hands over changed (the same projection), and reads the join once: today it holds a second subscription
  to `watchProviders` beside `configGroupsProvider`. 4. A refresh (`_replaceServers`, `config_repository.dart:505`)
  skips the `UPDATE` of a row whose values are unchanged, and writes updates, deletes and inserts through a drift
  `batch` in the same transaction, keeping each side effect (`_selectProviderAutoIfSelected` for a deleted selected
  row, `_announceSelectionMoved`, `_moveUpdateRoute`, `_settleFavouritesChoice`) with its present meaning;
  `addConfigs` (`:224`) the same where it does not need each id back.
- vpn — 5. `_corePoolNames` (`session_records.dart:194`) in linear time: keep per base name the next counter to try,
  still checking `taken`, since a remark can itself read `X (2)`. The names must stay exactly the core's (`ProxyNames`
  in the core): `test/data/vpn/proxy_names_test.dart` and `session_records_test.dart` hold that, and a new case with
  hundreds of servers sharing a remark, some remarks already spelled `X (n)`, compares against the present loop.
  6. `_rebuildRedactor` (`vpn_service.dart:356`) runs only when what it is built from changed.
Contract: none new. The mechanism is the one in place — providers derived from `configGroupsProvider` — given a
narrower input; no second path for reading the stored servers.
Design: none.
Copy: none.
Flows: AF-01 (connect, reattach), AF-02 (connect); UC-02, UC-03.
Done when:
- A test seeds made-up servers (N ≥ 4 000, generated in the test: mixed vless/ss/trojan/hysteria2, half of them
  sharing remarks; never the person's list, whose links are live) and shows, with `container.listen` counters, that
  saving every server's ping and toggling a star rebuild neither the link checks, nor `autoLeftOut`, nor
  `rememberStored`; and that a refresh with the same body issues no `UPDATE`.
- `dart run tool/areas.dart --files <changed files>` lists the tests; they pass with `flutter test --concurrency=2`.
- `flutter analyze` is clean; `dart run build_runner build --delete-conflicting-outputs` leaves no diff.
- `report.md` holds, before and after, the synchronous time of one ping save and of one refresh of the same body
  on the N-server seed, measured on this machine, and the time of one read of the join on that seed.
Base: oss at 84bfebe

## Notes

Trap: `_storedLinkChecks`' comment already says a ping leaves its result equal; the cost is in computing it to find
that out. Equality on the projection must be cheap (compare lists of strings element by element, not a hash of the
whole set rebuilt each time).

`HomeController` re-reads the join with `loadProviders()` in nine places (`home_notifier.dart:487` and on). Leave
them unless the measurement shows them on a path a user repeats; report the number either way.

## Done

The pull request for `b0702` (four commits), 14 Dec 2026. Measured on a made-up seed of 4 000 servers on this
machine, synchronous work: one ping save 351 → 81 ms, a refresh of an unchanged body 565 → 53 ms with 4 000 row
updates → 0, one read of the join about the same (62 → 74 ms, one sample). Ping and star saves make no
`rememberStored` call and recompute none of the derived providers; What applies no longer rebuilds on them. The core's
proxy names are kept exactly, checked against the old loop on more than 800 repeated and numbered remarks.
`HomeController` still has nine `loadProviders()` call sites; Ping all now reads one provider at a time where it read
all of them again. Not measured on the phone; the store on the UI isolate stays B-0169's.

## Cost

- builder: Codex (`gpt-6.2-sol`, xhigh), two rounds: the first about 28.4M input tokens (28.2M cached), 67k output,
  34 minutes; the second ran out of its five-hour window after writing its commit and report.
- reviewers: security-reviewer (Claude Code, Opus) 113k tokens, 28 calls, 4 minutes, nothing to fix; domain review in
  agy (Gemini 4 Neon High), one should-fix and two nits, all fixed in the second round. No blocking finding.
