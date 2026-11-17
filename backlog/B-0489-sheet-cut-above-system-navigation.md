# B-0489: On the phone, a sheet ends above the system navigation bar with a border under it

Domain: app-ui, platform
Kind: defect
Weight: gets in the way
Found: 2026-11-16, the person, on the phone
Related: none

## What happens

A sheet (F6) shows its border along its bottom edge and does not paint the area under the system
navigation bar, so it looks cut off above the bar.

## What should happen

The sheet runs to the screen's edge: its `surface` continues under the system navigation bar, and no
border line shows along its bottom.

## How to see it

Open any sheet on the phone (server choice, add config): the Xiaomi phone on MIUI 14 (Android 13).

## Notes

`GlitchSheet` (`lib/core/ui/glitch_sheet.dart`) already means to run to the edge: it pads its bottom by
`MediaQuery.padding.bottom`. But the app never asks Android for edge-to-edge
(no `SystemUiMode.edgeToEdge`, no transparent `systemNavigationBarColor`). Below API 35, the window
then ends above the navigation bar, so that padding is 0 and the system paints the bar its own colour.
The sheet's `RoundedRectangleBorder` also draws its side on all four edges, the bottom included.

Likely fix:
- draw edge-to-edge on Android, with a transparent navigation bar whose icons follow the surface's
  brightness;
- check that every screen keeps its content above the bar's inset (the bottom navigation, Home's
  column, the pushed screens);
- give the sheet's border no bottom side.

Walk it on the phone, in gesture and three-button navigation.

## Done

d1e60698, e9452dd3, ae6ac9f3. The app draws edge-to-edge on Android with a transparent navigation bar
whose icons follow the surface, so a sheet's surface runs to the screen's edge; the sheet's border runs
along its top and sides only. Walked on the phone in gesture and three-button navigation: the sheet
reaches the edge, Home's bottom bar and column and the pushed screens stay above the inset. Not walked:
a light theme on the phone (a unit test covers the icons' brightness) and an Android tablet's drawers.

## Cost

fullstack (Sonnet): about 171k tokens, 92 tool calls, 16 minutes; the coordinator read the branch.
