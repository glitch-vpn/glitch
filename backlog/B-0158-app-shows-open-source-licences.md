# B-0158: The app shows its open-source licences

Domain: release, app-ui
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0076 (M10)
Depends on: nothing
Size: S

## What happens

The app shows no licences.

## What should happen

Flutter's licence registry plus the engines' and the fonts'; `NOTICE.md` checked against the engines
shipped. The pages do not draw the page yet: it goes to the design through the coordinator first.

## Decided, 2026-11-16

The person: the licences live in About (K20), behind a row that opens a drawer. The designer draws it:
the entry row, the grouped list (the app, the core and its engines, the fonts and icons, the Flutter
packages), one licence's text, on desktop, phone, tablet and TV, and a one-line note that the
distributed app is a GPL-3.0 combined work, with a link to its source.
