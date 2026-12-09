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

2026-11-16: drawn in b9351ee7 (NS10, NS11, NM44–NM46, TV40, TV41, TB18; K20). The person allowed the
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
Base: oss at e651a2fb.

## Built, 2026-11-16

A fullstack agent built it in four commits on desktop and phone:
- the panel in the drawer and the sheet, with the next step for a text;
- the manifest of the core, its engines and Wintun (Windows only), registered lazily at start;
- the Flutter packages from the registry;
- the corrected NOTICE.md;
- 20 new goldens in four themes and 48 moved by the About row.

The licences are confirmed against the module proxy at the core v0.2.21 go.mod:
- Xray MPL-2.0;
- mihomo GPL-3.0;
- sing-tun GPL-3.0-or-later;
- AmneziaWG and wireguard-go MIT;
- tun2socks MIT;
- gVisor Apache-2.0;
- libglitchcore MIT;
- Wintun 0.14.1's Prebuilt Binaries License.

Rows for libglitchcore and wireguard-go are added beyond the drawing, and sing-tun reads «GPL-3.0-or-later»; the design learns of both. In review before the merge.

Open:
- The engines' transitive Go modules (hundreds) have no rows. Their MIT and BSD notices travel with copies, so the core's release generates one notices file that the app carries as one more entry; taken into B-0159.
- Wintun's licence lets its unmodified DLL be redistributed beside software that uses it only through its API. GPL-3.0 clients such as sing-box ship it the same way. Whether that satisfies the GPL combined work is the person's call.

## Done

5e5384b8..7c1c302d. About ends in «Open-source licences», opening the drawer on the desktop and the
sheet on the phone. The list holds:
- the GPL-3.0 line with «Source code» at the running version's tag, opened on a tap only;
- the app, the core and its engines (with `sing`), the fonts and icons, and the Flutter packages;
- each row's licence named by how its text opens, or no name where that is unsure.

A row opens the text, with indents kept and wrapped bullets joined. ← and the system back return to the
list at its place, and the catalogue is read once per panel. A test ties every engine to a registered
licence. NOTICE.md and docs/map/release.md say what each component is licensed under.

TV (TV40, TV41) lands with B-0469's Settings slice, and the tablet (TB18) with B-0478. The engines'
transitive Go modules are B-0159's. Left as they are:
- a failed read shows the GPL line with «Try again» and no message of its own;
- the section titles' spacing in the sliver list repeats `GlitchSection`'s two numbers until a sliver
  form of it exists.

## Cost

- copywriter (Sonnet, medium): about 78k tokens, 17 tool calls, 2 minutes.
- fullstack (Sonnet): about 269k tokens, 132 tool calls, 18 minutes; after the review about 404k, 92
  tool calls, 26 minutes.
- domain-reviewer (Opus, high): about 298k tokens, 76 tool calls, 13 minutes; two blocking findings.
