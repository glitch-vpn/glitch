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

## Done

The pull request for `b0710`, 14 Dec 2026. The editor's gutter is laid out under the same caps as the highlighting and
its wrapped line counts are kept per text, width, style and scale; a QR code is encoded once per payload and drawn with
`QrImageView.withQr`, and whether a payload fits is counted in bytes against Version 40-L's 2 953 instead of building a
code to find out. Same harness before and after: a 1 MB paste and a keystroke 740 / 685 ms → 432 / 406 ms; a long
link's QR, ten checks of whether it fits 275 → 0 ms, ten parent rebuilds 647 → 6 ms.

## Cost

- builder: agy (Gemini 4 Neon medium), one run of about 10 minutes; its commits' co-author lines restored by the
  coordinator.
- review: the coordinator read the code diff whole (about 110 lines, no high-risk area); one name changed.
