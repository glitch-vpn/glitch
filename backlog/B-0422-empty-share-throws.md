# B-0422: Share with nothing to share throws

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-14, M9's second walk on Windows (oss 7e96cd84)
Related: B-0399
Milestone: B-0401 (M9)

## What happens

Info → Logs (or the Routing Inspector) with no records → Share → the drawer's Share: nothing happens on screen
and the console has `Invalid argument(s): text provided, but cannot be empty` (`SharePlus.share` ←
`text_sharer.dart:16` ← `record_share.dart:130`). Copy and Share stay enabled with an empty preview. The empty
hand-over predates M9 (`LogsController.share`).

## What should happen

With nothing to share, Copy and Share are disabled (or Share is not offered), and nothing throws.

## Done

The rebased c5b1883b: Copy and Share are disabled while the preview is empty; the sharer takes an empty text
without calling SharePlus.
