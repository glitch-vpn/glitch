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

## Card
Goal: About ends in «Open-source licences», which opens the list: one line saying the app as a whole is
GPL-3.0 with a link to its source at the running version's tag, then the components in four groups (the
app, the core and its engines, the fonts and icons, the Flutter packages), each naming its licence; a row
opens the licence's text as the next step of the same container.
Out of scope: TV (TV40, TV41 land with the TV Settings slice of B-0469) and the tablet (TB18, with
B-0478); the release's source archive (B-0157); the dependency audit (B-0159).
Domains: app-ui (the About row, the list and the text in the F12 drawer on the desktop and the F6 sheet
on the phone); release (the licence texts the registry lacks: the core, xray, mihomo, AmneziaWG and
wireguard-go, sing-tun and tun2socks, Wintun on Windows, the fonts and the icons, as assets registered
in Flutter's `LicenseRegistry` at start, checked against what ships and against `NOTICE.md`).
Contract: none; the list reads `LicenseRegistry`.
Design: K20 and NS10, NS11 (desktop drawer), NM44–NM46 (phone sheet); the pages win.
Copy: the About row, the GPL line and its «Source code» link, the four group titles, and the empty and
loading states if the frames draw them; the person approved the drawn strings (2026-11-16).
Flows: About on Windows and on the phone.
Done when: goldens of NS10, NS11 and NM44–NM46 in the four themes; a test that every engine shipped on a
platform has its licence in the registry; `flutter analyze` clean and the tests `tool/areas.dart` names
pass; the source link opens the tag of the running version in the browser on an explicit tap only.
Base: oss at e47a2615.
