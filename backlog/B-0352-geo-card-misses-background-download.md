# B-0352: The geo card shows «downloading 0 B» while a background download runs

Domain: app-ui, data
Kind: defect
Weight: cosmetic
Found: 2026-11-05, the re-review of B-0324
Related: B-0324

## What happens

Jobs on one geo address run one at a time in `GeoPipeline`. A manual refresh tapped while a background
download of the same address runs waits behind it, and the card shows «downloading 0 B» for as long as that
transfer takes (up to 30 minutes): the card sees only the progress of a download it started itself.

## What should happen

The card shows the progress of whatever download is running for the address.

## Notes

Needs a per-address progress channel on `GeoPipeline` that `GeoSettingsController` subscribes to.

## Card
Goal: A geo card shows the progress of whatever download runs for its address: one the user started, a background one, or one already running when the card opened.
Out of scope: the order jobs run in (one at a time per address stays); the card's look and copy; a second progress channel for the off-isolate cut, which reports no bytes.
Domains: data (`GeoPipeline` in `lib/data/geo/geo_pipeline.dart` publishes the transfer of each address while `refreshSource` runs, whoever called it, and nothing once it ends), app-ui (`GeoSettingsController` in `lib/features/settings/application/geo_settings_controller.dart` draws `download` from that channel for its two addresses, so a tap that waits behind a running download shows that download's bytes).
Contract: none outside these two files; the channel's shape is the builder's, a stream or listenable per address held by the pipeline, with no address in a log.
Design: none; the card's bar (determinate with a total, indeterminate without) is drawn as today.
Copy: none.
Flows: from `dart run tool/areas.dart --files <changed>`.
Done when: a pipeline test where a second `refreshSource` on the same address waits and its listener sees the first transfer's bytes; a controller test where a background refresh of the address moves the card's `download` and clears it at the end, and one where the card opens mid-download; `flutter analyze` clean; the areas' tests pass; `dart run tool/areas.dart --check`.
Base: oss at 38dfa839.

## Done, 2026-11-10

`3f4fc26a`: `GeoPipeline.watchTransfer(url)` carries the bytes of whatever `refreshSource` runs on an
address and clears them when it ends, a throw included; `GeoSettingsController` follows it for its two
addresses, so the card draws a background download, one running when it opened, and its own. `onProgress`
left `refreshSource`, since the channel replaces it.

Verified: `flutter analyze` clean, the whole suite (4001 passed, one skipped). On d3c7fce1, a changed
Geosite address started a background download of an 82.5 MB file and the card counted it up from 1010 KB to
82.5 MB / 82.5 MB, then cleared; a tap on Refresh during it was dropped and the count went on.

Not done: the card keeps its old date and size once a background download ends, until it is opened again
(B-0383, as it was before this card).

## Cost

One `fullstack` agent (Sonnet, the type's effort), about 19 minutes, one commit, no blocking finding; the
coordinator read the diff whole, since it touches no high-risk area, and fixed one wrapped comment line.
