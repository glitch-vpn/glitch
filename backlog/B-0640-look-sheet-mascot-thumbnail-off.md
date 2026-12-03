# B-0640: The mascot's thumbnail in the Connect button sheet is out of proportion

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-12-03, the person, on the phone (`app.glitch.vpn.debug`, a debug build of f76add8df)
Related: B-0628

## What happens

In the sheet that chooses the Connect button (NM55, K43), the Glitch Dog thumbnail's proportions and the
position of its mask are off: not as the design draws it.

## What should happen

The thumbnail is drawn as K43 and NM55 draw it.

## How to see it

Phone, Settings › Connect button: the sheet's Glitch Dog thumbnail.

## Card
Goal: the Glitch Dog thumbnail in the Connect button sheet matches K43 and NM55, on every shell that shows it.
Out of scope: the Power Comet thumbnail unless it is off the same way; the Home style thumbnails.
Domains: app-ui — the look thumbnails (`lib/core/ui/thumbnails/`) and the sheet in
`lib/features/settings/presentation/home_style_rows.dart`.
Contract: none.
Design: K43 (the thumbnails, sizes and art) and NM55 (the sheet); NS17 and NP37 show the same thumbnail inline.
Copy: none.
Flows: the sections `dart run tool/areas.dart --files <changed files>` names.
Done when: `settings_connect_button_mobile_*` and the inline thumbnails' goldens match K43 (the cause and the
measurements in the report); the goldens that move are redrawn and read; named tests pass; `flutter analyze`
clean; `tool/merge_task.dart <branch> --dry-run --goldens` passes.
Base: oss at 5495363f0

## Done
3d03d1cc5, 9724b7539 — the visor was stretched across a box meant for the design's full-canvas art (1.2 dog widths, the nose hidden); the frame and lens now sit as K43's rectangles. The TV's choice list showed a clipped corner of the thumbnail and now draws it whole at 28. The coordinator redrew the announcement switches goldens the change moved.

## Cost
- fullstack, Sonnet: 160k tokens, 60 tool calls, 9 min; the coordinator redrew 4 goldens.
