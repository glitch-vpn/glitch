# B-0252: The home lacks K9's status line and still draws the old connection panel

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the build of B-0116 (the select-server button and the status bar)
Related: B-0116, B-0063, B-0052
Milestone: B-0071 (M5)

## What happens

- The home draws no K9 status line under the mascot («Not connected», «Connected», …), which SS1/SM1
  draw.
- `home_screen.dart` `_ConnectionInfo` still draws the connection-info panel the pages no longer have:
  on the simple desktop it duplicates the status bar's Details, on the phone the pages move it to the
  Info destination.
- `lib/gallery/fake_screens.dart:296` still draws the old stand-in «Change» button.
- The status bar's Details panel draws no copy control per address, while K5 gives each address one.

## What should happen

K9 under the mascot as the pages draw it (its words are in `connectionInfo.state.*` and
`home.status.notConnected`); `_ConnectionInfo` deleted from the home; the gallery draws the real
select-server button; the Details addresses copy as K5's do. Goldens redrawn where they move.

## Notes

With several subscriptions the status bar speaks for the selected provider's subscription, else the
provider used last that has one, else any (B-0116's choice, the pages draw one).

## Done

bac0f71, 3679f33: K9 under the mascot (status, the live node by `liveNode()`, the phone's timer and traffic), `_ConnectionInfo` and `ConnectionInfoPanel` deleted, the gallery draws the real select-server button, Details addresses copy through the F1 icon button, the connected mascot in each theme as the pages draw it. Not walked live. Left: B-0254.
