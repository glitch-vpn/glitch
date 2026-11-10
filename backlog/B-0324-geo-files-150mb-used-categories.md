# B-0324: Geo files are capped at 40 MB and kept whole

Domain: data, vpn, app-ui, copy, design
Kind: decision
Weight: gets in the way
Found: 2026-10-28, the person's review of how strict the rules are against other clients
Related: B-0232
Milestone: B-0067 (M1)

## What happens

A geo file over 40 MB is refused, and a fetched file is kept whole.

## What should happen

The person, 2026-10-28: download up to 150 MB, keep only the categories the rules use, merged and deduplicated across every rule's files, and drop the original. The cost, a full download on each refresh even when a rule uses a few kilobytes, is accepted.

## Plan, 2026-10-29

All in this app; the core and plugin already read a cut-down, renamed `.dat` on both engines (B-0281), and
`docs/map/vpn.md` keeps geo trimming out of the plugin.

1. `geoTagsWantedByUrl(allGroups)`: the union of codes per address over every stored group, switched-off
   groups included, so switching one on needs no download.
2. `GeoTransport` streams the body to a temporary file in the blob folder, hashing as it goes, cap 150 MB
   inclusive; the total timeout grows to 30 minutes.
3. `reduceGeoFile` streams the file with a fixed window in an isolate and keeps the wanted records: the
   held file, the full tag list, the held tags.
4. Schema step: `GeoSources.upstreamSha256`, `upstreamBytes`, `GeoTags.held`; `sha256` keeps naming the
   held file, so `buildAssets` and the B-0281 names stand.
5. The fetcher keeps the ETag and `.sha256` checks against the upstream digest, and fetches anyway when a
   wanted code is not held; it writes the held file, drops the original, and records the fetch and tags in
   one transaction; a failure leaves the held file.
6. Rule writes and switching a group on schedule missing codes; `validateGeoRules` gains "the source has
   it, the held file lacks it"; removing a code shrinks the held file locally.
7. Existing installs: one local pass cuts each stored file down; rows refused under 40 MB are fetched at
   once.
8. Docs, and a live walk on both engines.

Decided by the coordinator: one held file per address, each group still checked against its own file
(B-0281); a user's code still waiting follows B-0318 (a user's block or proxy rule refuses the connect, a direct or provider rule is left out and named).
The person, 2026-10-29: the user chooses whether background geo downloads wait for Wi-Fi (an unmetered
network); the default is to wait. A download the user starts (a refresh, a new rule) goes on any network.
The setting needs a frame and copy first (design batch with B-0315, B-0320, B-0323).

## Card
Goal: Geo files up to 150 MB are fetched and kept as only the categories the rules use, per the Plan above.
Out of scope: the Wi-Fi-only setting's screen and copy (its frame is being drawn; until it lands, background geo downloads keep today's network behaviour); the published pages (pre-release).
Domains: data (geo transport, reduction on a worker, schema step, fetcher, rule validation, the one-time pass on existing installs)
Contract: the schema step (GeoSources.upstreamSha256, upstreamBytes, GeoTags.held)
Design: none for this card's part
Copy: none
Flows: from `dart run tool/areas.dart --files <changed>`; a live walk on both engines by the coordinator
Done when: the Plan's steps 1–7 with tests (a 150 MB cap inclusive, a cut that keeps exactly the wanted records, a missing code refetched, a failure leaving the held file, the existing-install pass); docs/map updated; areas' tests and analyze clean
Base: oss at the commit the launch names

## Decisions, 2026-11-05

The person: the «Wi-Fi only» toggle lives in General settings on the phone, not in a group's Geo files;
the desktop has no such toggle and always counts as unmetered, so its background downloads run on any
network. B-0315's «Download updates» opens its choices in a sheet (a drawer on the desktop), the chosen
server being part of «Through a server», not a row of its own.
The person, 2026-11-05, later: the default is any network — the phone's «Wi-Fi only» toggle is off unless
the user turns it on (this replaces 2026-10-29's «the default is to wait»). The toggle sits in the phone's
CONNECTION block, which both depths show.

## Data part merged, 2026-11-05

oss through c06a1caa (schema v24): the cut to the rules' categories, the 150 MB streamed download with
backpressure, settling on start and rule changes, a waiting code refusing a block or proxy rule, the watch
path's origin check, reviewed twice. Left: the phone's «Wi-Fi only» toggle (CONNECTION, off by default) and its
copy; a live walk on both engines with a real large file; B-0352 (the card's progress).

## Done, 2026-11-10

The data part is `c06a1caa` and before (schema v24); the phone's «Background downloads on Wi-Fi only»
toggle, off by default, is in CONNECTION with its gate on background geo downloads (`3d6f53ab`,
`a3465c1e`, `de15d933`); the card's progress for any download of its address is B-0352 (`3f4fc26a`).

Walked on d3c7fce1 (debug build at `6bc71cc4`): the user's Geosite address set to a public 82.5 MB file was
downloaded in the background at once and held as 4.75 MB, only `category-ru` and `category-ads-all`, which
the group's rules read, with no copy of the original left on disk. Connected on xray (vless xhttp) and on
mihomo (an AmneziaWG server of the user's own), the session's geo version carried the cut file, and on each
a site under `category-ru` (`direct`) saw the device's own address, a site outside it saw the server's,
and an ad domain under `category-ads-all` (`block`) did not answer. The address was put back afterwards
and the file held before was reused without a download.

Not walked: a refresh on Wi-Fi only with the phone on mobile data; Windows, which needs an administrator
session to connect.

## Cost

The data part's agents are on record in its merge (2026-11-05). This close: the coordinating session's walk,
and one `fullstack` agent for B-0352 (its card says what it cost).
