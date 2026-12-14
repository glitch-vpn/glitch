# B-0716: On a 1024×768 screen the advanced Home's window is wider than the screen

Domain: platform, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-14, B-0187's walk in the virtual machine (B-0697)
Related: B-0034

## What happens
With the advanced Home (the table) on a 1024×768 screen, the window grows wider than the screen, so its right part
cannot be seen; the walk read SP28 off Marionette's element list rather than a screenshot.

## What should happen
The window never grows past the screen's work area; the advanced Home fits or scrolls inside it.

## How to see it
In the walk machine (1024×768), switch Settings › General to the advanced depth and open Home.

## Notes
Not checked against `main`: whether this predates B-0187. The window sizer is `lib/app/window_sizer.dart`.
