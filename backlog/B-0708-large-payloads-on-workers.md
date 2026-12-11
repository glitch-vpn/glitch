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
