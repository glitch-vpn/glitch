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

2026-11-16: drawn in 84bffc16 (NS10, NS11, NM44–NM46, TV40, TV41, TB18; K20). The person allowed the
«Source code» link to `github.com/glitch-vpn/glitch-client` at the version's tag, and CLAUDE.md names it
beside the docs address. On TV the address is written out, since there is no browser. To confirm in code:
- the core's own licence;
- Wintun's licence, against what ships;
- the Flutter packages' licences, from the registry and NOTICE.md rather than the drawing.
