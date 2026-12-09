# B-0006: Read a Clash document that is pasted or picked, not only one a subscription answers

Domain: data, platform
Kind: debt
Weight: gets in the way
Found: 2026-10-20, the uncommitted work's analysis (W4)
Related: B-0008, B-0028

## What happens

The committed app reads Clash or mihomo YAML only as a subscription body; a pasted document is split
into lines and yields nothing. The uncommitted work moves the Clash reader verbatim out of
`subscription_body.dart` into `lib/data/sources/clash_document.dart` (`parseClashProxies`, returning
`BlobParseResult?`), and `parseConfigBlob` tries it first. A test in `link_parser_test.dart` holds a
document arriving three ways. It also adds `pick_config_file.dart` and the `file_selector` dependency
(BSD-3-Clause, no telemetry).

## What should happen

Land the reader and its test now. Hold `pick_config_file.dart` and `file_selector` back until a live
caller lands: the design hides Import Config for now, which would leave the picker with no caller
(delete rather than deprecate). B-0008's exe browse needs `file_selector` too; if it lands first, the
dependency comes with it.

## Notes

A pasted document is parsed on the UI isolate, unlike a subscription body. With a 2 MB cap on files it
is acceptable, but B-0028's nested-YAML cost now applies to a paste as well.

## Done

`545e1ca`, `c33103f`: the reader moved verbatim into `clash_document.dart`, and `config_blob.dart` decides which reader a pasted blob goes to, so no import cycle is left in `lib/data/sources/`. An AmneziaWG paste still parses as AmneziaWG.

## Cost

From the agents' notifications.

| Role | Model | Effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|---|
| fullstack | opus | medium | 103k | 52 | 9.6 | 0 (read whole by the coordinator; the import cycle sent back once) |
