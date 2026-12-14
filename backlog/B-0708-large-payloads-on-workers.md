# B-0708: Large files and payloads are read, hashed and decoded on a worker

Domain: data, vpn
Kind: defect
Weight: gets in the way
Found: 2026-12-11, B-0169's sweep of the UI isolate
Related: B-0169

## What happens

- `GeoPipeline` hands whole geo files (up to 150 MB upstream) to `Isolate.run` by capturing their bytes in the
  closure (`lib/data/geo/geo_pipeline.dart:616`, `:639`), which copies them on the UI isolate; `_tagsIn` (`:696`) reads
  a file there first. `reduceGeoFile` already does it the right way: it passes the path and reads in the worker
  (`geo_reduction.dart:48`).
- SHA-256 of a download runs per chunk on the UI isolate, for geo files (`geo_transport.dart:376`) and the app update
  (`app_update_downloader.dart:148`), with a progress event per chunk (`geo_pipeline.dart:197`).
- Text is decoded or measured on the UI isolate before its worker: a received document up to 8 MB
  (`lib/data/vpn/received_document.dart:93`), a subscription body (`subscription_client.dart:64`, read at
  `subscription_refresher.dart:611`), and `exceedsPayloadLimit` encoding the whole text to measure it
  (`lib/data/sources/payload_limit.dart:16`).

## What should happen

Workers get paths or bytes (`TransferableTypedData` where bytes must cross) and return through `Isolate.exit`; hashing
and decoding happen there; progress is published at most about ten times a second.

## Card

Goal: building geo files, downloading an update or a geo file, and receiving a large subscription or document do not
make the interface stutter.
Out of scope: the store; parsing, already on workers.
Domains:
- data — 1. The geo slice and merge workers take paths and read inside, as `reduceGeoFile`. 2. Hashing in the worker
  that writes or reads the file, or of the written file at the end. 3. Bytes go to `parseOnWorker` and are decoded and
  measured there.
- vpn — nothing beyond the geo files it is handed.
Contract: none.
Design: none. Copy: none.
Flows: the geo and update sections `dart run tool/areas.dart --files` names.
Done when: the geo, update and subscription tests pass; `report.md` holds the UI isolate's busiest frame while a
made-up 50 MB geo file is built, before and after.
Base: oss at the time of launch

## Done

The pull request for `b0708`, 14 Dec 2026. Building a geo file, hashing a downloaded geo file or app update, and
decoding a subscription or a received document run on workers; a geo record is framed without boxing its bytes. On a
made-up 50 MB geo file on this machine: the build went from about 505 ms to about 140 ms and a reuse from 73 to 22 ms.
The worst lateness of a 1 ms timer on the UI isolate did not improve (about 10–13 ms before, 11–21 ms after): the
protobuf work was already on a worker before this card, and the 20 ms turns are put down to garbage collection of the
worker's large buffers on the shared heap. Not measured on the phone.

## Cost

- builder: Codex (`gpt-6.2-sol`, xhigh), one run, unable to run Flutter in its sandbox; Grok 4.7 high in Cursor
  verified it and built the second round; agy (Gemini 4 Neon medium) the third, its commit made by the coordinator.
- reviewers: security-reviewer (Claude Code) 81k tokens, 18 calls, 3 minutes, two nits; domain review in agy (Gemini
  4 Neon High) twice: three should-fix and nits, then one should-fix in the tests. No blocking finding.
