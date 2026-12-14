# B-0704: Auto hands the core the 50 servers with the best ping

Domain: data, vpn
Kind: decision
Weight: blocks a release
Found: 2026-12-11, the person, with a subscription of 4249 servers; B-0169's analysis
Related: B-0169, B-0702

## What happens

Auto across every provider (the default selection), a group's Auto and Favourites' Auto hand the core every server
of the pool: `connectPoolFor` (`lib/data/repositories/active_connection.dart:112`) → `narrowToEngine` → every link
(`home_notifier.dart:782`, `vpn_service.dart:624`). With an aggregator's list the core gets a balancer of ~4 200
outbounds, holds them all and probes each one.

## What should happen

A balancing pool holds at most the 50 servers with the best last ping; a pool of 50 or fewer is unchanged.

## Decision, 2026-12-11 (the person)

Auto pools the 50 best servers by the last ping, the unpinged after the pinged; the engine is chosen as today.
Weighed: right. A url-test or least-ping group in sing-box and mihomo holds every outbound it is given and probes
each at every interval, which is why users of large free lists cut them with a filter, and v2rayNG has no Auto across
a subscription at all; a cap chosen by the ping the app already measured keeps the balancer's live choice among
servers known to answer, at a bounded cost to the core. What it costs: the ranking is the last ping-all, not live, so
a server that recovered stays out until the next ping of every server, and right after an import, before that ping
ends, the first 50 in the store's order are taken. The better variant is to cap after the engine is settled: the 50
are then all carried, and the left-out line keeps meaning what the engine cannot carry, not «outside the 50». What it
changes in the build: one step after `narrowToEngine`, shared by the connect and `sessionPoolFor`, so the rule
screens agree with the connect; no copy, no frame.

## Card

Goal: Auto connects through the 50 best servers of its pool, however many are stored.
Out of scope: a setting for the size (the person chose a fixed number); re-ranking during a session; the ping of
every server (B-0169); the work per store write (B-0702).
Domains:
- data — the cap: after `narrowToEngine` for a pool across providers, and after `connectPoolFor` for a provider's own
  Auto, a balancing pool (`SelectedBalancer`, `SelectedAllProviders`; never `SelectedServer`) keeps at most
  `autoPoolSize` servers, chosen in the order `serversByPing` gives (`lib/data/server_choice.dart:22`: measured first,
  then unmeasured and failed, the store's order among ties) and then handed over in the store's order, as today; the
  positions the core reports are read against `ConnectPool.serverIds` as before. `providers` and `fingerprint` are
  recomputed from the servers kept (a provider none of whose servers made the 50 is not in the pool). One step used by
  `sessionPoolFor` (`active_connection.dart:173`) and the connect at `home_notifier.dart:782`, so the two cannot
  disagree. `autoPoolSize = 50` lives in `active_connection.dart`, the one place the number is written.
- vpn — nothing in `VpnService` changes: it receives a shorter pool. Check that `connected_server_ids`, the reattach
  and `LiveBalancedPool(count)` (`active_connection.dart:403`, drawn by `LiveNode.balancer` in
  `lib/data/live_session.dart:253`) read the pool handed over, and report what the count shows.
Contract: none new. The cap is a parameter of the existing pool (`ConnectPool`), not a second kind of pool.
Design: none. The left-out line (K10, K11 under the Auto row) is unchanged: it names what the engine cannot carry,
computed over every server as today.
Copy: none.
Flows: AF-01 (connect, reattach); UC-02, UC-03.
Done when:
- Tests in `test/data/repositories/` show: a pool of 51+ servers keeps the 50 best by ping in the store's order; one
  of 50 or fewer is unchanged; unpinged servers come after pinged ones; a pinned server (`SelectedServer`) is never
  capped; across providers the cap follows the engine's narrowing; `sessionPoolFor` and the connect hand over the
  same ids.
- `dart run tool/areas.dart --files <changed files>` lists the tests; they pass with `flutter test --concurrency=2`.
- `flutter analyze` is clean; `dart run build_runner build --delete-conflicting-outputs` leaves no diff.
- `docs/map/vpn.md`, where it describes the pool of Auto, says it is capped and how it is chosen.
Base: oss at B-0702's merge commit (it changes `active_connection.dart` too)

## Done

The pull request for `b0704`, 14 Dec 2026. Auto hands the core at most the 50 servers of its pool with the best ping,
in the store's order (unmeasured and failed servers after the measured ones, so a fresh subscription still connects);
a pinned server and a pool of 50 or fewer are unchanged; the engine is chosen over the servers handed; the rule
screens and What applies rank by the same pings as the connect, and a pool the cap leaves whole still recomputes
nothing on a ping save. A test drives the controller's connect over 4 000 made-up servers and checks the 50 handed.

## Cost

- builder: Grok 4.7 high in Cursor, two rounds; a third round of docs and two nits in agy (Claude Opus medium, about
  3 minutes) after agy's Gemini window ran out mid-start.
- reviewer: domain-reviewer (Claude Code, Opus, xhigh) twice, 158k then 175k tokens: one blocking (the rule screens
  capped on stale pings while the connect read fresh ones) and two should-fix, all fixed.
