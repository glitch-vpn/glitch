# B-0420: The empty Check address field ends 8 px short of the controls beside it

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-14, M9's walk on Windows
Related: B-0391
Milestone: B-0401 (M9)

## What happens

Settings → Connection (Advanced) on the desktop: the empty Check address field's right edge stands 8 logical px
inside the other controls' right edge.

## What should happen

The field ends where the column's controls end, as K15 draws it.

## Done

Gone with B-0421: the field left the row for the ping address panel.
