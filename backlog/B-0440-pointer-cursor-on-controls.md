# B-0440: Interactive elements do not show the pointer cursor on the desktop

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-14, the person's walk of the desktop app (M9, B-0401)
Related: B-0401

## What happens

On the desktop almost no interactive element changes the cursor to a pointer on hover; the ping button is the one that does.

## What should happen

Every control a click acts on shows the pointer cursor on hover, from the shared surface every control is built on.

## How to see it

Windows: hover rows, chips, segments, toggles, menu items.

## Evidence

The person's report, 2026-11-14.

## Notes

## Done

36ed8743, ff473734: every control a click acts on shows the hand through `glitchClickCursor`, a disabled one the arrow, buttons included. Walked on the M9 walk at d2ca2b6a (phone and Windows, 2026-11-14) through the app's own mouse tracker over seventeen kinds of control.
