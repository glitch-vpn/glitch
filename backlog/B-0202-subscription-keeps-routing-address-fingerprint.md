# B-0202: A subscription keeps the routing address it named last, and its own fingerprint

Domain: data, vpn
Kind: idea
Weight: blocks a release
Found: 2026-10-21, the person, on what a user sees of the addresses a provider names
Related: B-0201, B-0133, B-0025, B-0199, B-0208
Milestone: B-0067 (M1)
Depends on: nothing
Size: S

## What happens

An `autorouting` address is re-read from every response and kept nowhere, so nothing can show it; a
TLS fingerprint can only be one for every provider.

## What should happen

The provider's row keeps the routing address the last response named, for showing only: the refresh
still reads it from each response and never dials a kept one. The row also keeps the provider's own
fingerprint, null meaning the one in Settings; connect passes the provider's when it has one. Both
columns land in the same v10 as B-0025's 38l, so the schema moves once. `routing.md`'s «Nothing
stored» is reworded with B-0199: stored to be shown, never to be fetched from.

## Card
Goal: Schema v10 carries what three cards need, so the schema moves once: the provider's last
`autorouting` address and its own TLS fingerprint (this card), and the ids of the rows the connect handed
the core (B-0209). Then a refresh whose subscription answers 304 still fetches the last `autorouting`
address (B-0208), and the live server resolves the core's index to a stored id (B-0209).
Out of scope: Any screen (the details are B-0201, the fingerprint select B-0133). `fallback_url` stays.
Domains: data (`lib/data/db/tables.dart`, migrations, `subscription_repository.dart`,
`subscription_refresher.dart`, `settings_repository.dart`, `active_connection.dart`); vpn (the connect
passes the provider's fingerprint where it has one, through the pinned plugin's `connect(fingerprint:)`).
Contract: none outside data.
Design: none.
Copy: none.
Flows: UC-06, UC-07.
Done when: schema v10 with `schemaVersion` bumped and the drift_dev dump, generate and steps run in
CLAUDE.md's order; a migration test from v9; tests for each of B-0202, B-0208 and B-0209's cases (the
reviewer's three reorder paths from B-0209 each name the right row); `flutter analyze` clean; `flutter
test test/data test/conformance test/features/home` green.
Base: oss at the commit that added this section.

## Done

Schema v10 (d916975): the subscription keeps the last autorouting address, a provider its own fingerprint, and the settings the ids a connect handed the core; the connect passes the provider's fingerprint where the engine lists it (e3e78cd). Two reviews (domain, security) found the stale record; fixed before the merge. Not yet walked live on the phone.
