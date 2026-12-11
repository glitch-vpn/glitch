# B-0710: The config editor and QR codes do their heavy layout once

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-12-11, B-0169's sweep of the UI isolate
Related: B-0169, B-0709

## What happens

- `wrappedLineCounts` (`lib/core/ui/config_editor/config_editor_body.dart:19`, called at `:294`) lays out the whole
  text with a `TextPainter` on every keystroke, for the gutter. Highlighting and folds are capped at 64 KB and 2 000
  lines (`config_syntax.dart:38`); this is not, and the add-config field takes pastes up to 8 MB.
- `GlitchQrCode.fits` (`lib/core/ui/glitch_qr_code.dart:30`) builds a whole `QrImage` on every build, then the view
  encodes again; the TV's share calls `fits` a third time (`tv_share_server.dart:32`). A long link is near version 40.

## What should happen

The gutter follows the highlighting's caps, or counts the lines in view; a QR is encoded once per text.

## Card

Goal: pasting a large list and showing a long link's QR do not stutter.
Out of scope: the rules' text mode parsing (B-0709).
Domains:
- app-ui — 1. The gutter's layout under the same caps as the highlighting. 2. One `QrImage` per `data`, kept in the
  State and drawn with `QrImageView.withQr`.
Contract: none.
Design: none: a gutter past the caps is drawn as the editor draws an unhighlighted text today; the coordinator checks
the pages say so before the build.
Copy: none.
Flows: the add-config and share sections `dart run tool/areas.dart --files` names.
Done when: the config editor and QR tests pass; a test pastes 1 MB and shows one layout of the gutter per keystroke at
most; goldens unchanged in CI.
Base: oss at the time of launch
