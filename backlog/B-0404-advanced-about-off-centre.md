# B-0404: The advanced window's About block sits left of centre

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-14, M9's B-0400, reading `test/golden/goldens/about_advanced_dark.png`
Related: B-0400
Milestone: B-0401 (M9)

## What happens

In the advanced window the About versions block (400 wide) is drawn at x 220–620 of the 1180 frame, left of
centre, where K20's rules centre it in its column.

## What should happen

As K20 draws it in the advanced window: the block centred in the column the page gives it.

## How to see it

`about_advanced_{dark,light}.png`; the advanced window → Settings → About.

## Notes

Not checked whether the rail's width or the settings page's own column explains the offset; read K20's
advanced frame for the column before changing anything.

## Done

0d545e59: every advanced settings tab took the 792 column, left-aligned; K20 and NP7 draw About in the
default 640 column, centred, in both windows.
