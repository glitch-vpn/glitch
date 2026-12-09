# B-0186: The pages draw the kill switch setting in Settings › Connection

Domain: design
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0179, B-0187, B-0379
Milestone: B-0075 (M11)
Depends on: nothing
Size: S

## What happens

K15 has no kill switch row.

## What should happen

The kill switch row in Settings › Connection, and what the app shows while it holds traffic. Drawn on
the pages first, through the coordinator (`docs/map/design.md`).

## Evidence

2026-11-06, the person's walk of the phone build: the phone's Settings has no kill switch either, so the row the pages draw covers the phone as well as Windows. The phone half, with Android's system lockdown, is B-0379.

## Decided by the person, 2026-12-09 (q157–q159)
- q159: the design is approved — the switch first in Settings › Connection (NS24, NP39, NM62), the dialog on turning it
  on that names the Start-menu item (NS25), the grey Home line while it holds (SS36, SP28, SM54), the toast «Kill
  switch is on. Connect first.» (SS38), no notification of the app's own, no row on the TV.
  Weighed: right; it follows q121 (the Start-menu escape named at the moment the switch is turned on), keeps yellow for
  connecting, and leaves the TV out where a stick has no VPN settings page to open.
- q157: turning the kill switch on turns «Launch at system start» on too; turning launch at start off while the switch
  is on shows a toast that the kill switch stays on, whose action opens the kill switch setting focused.
  Weighed: right; without it a restart leaves the PC with no internet and no window saying why, and the toast closes
  the same hole from the other side; it costs one toast, not a screen.
- q158: no detection of a public Wi-Fi's sign-in page (it would need a probe outside the tunnel). Instead the person
  asks for a way to let a public Wi-Fi's sign-in through while the switch is on; the wording is still to find.
  Weighed: right that the person needs to sign in without turning the whole switch off; a standing exception would be a
  standing hole — DNS and HTTP outside the tunnel on every network, where anyone can play the portal — so the
  coordinator proposes a window the user opens («Sign in to Wi-Fi»): for two minutes the block lets the system's check
  and a browser reach the portal, then closes by itself, as clients of this kind do it with an explicit action. The
  designer draws it and the copywriter words it; the person sees it before it is built.

## Decided by the person, 2026-12-09 (q165–q166)
- q165: no way to sign in to a public Wi-Fi under the switch: the user turns the kill switch off by hand; it is added
  if users ask (filed in Later). The round-2 frames for it go (NS28, NS29, NP42, SS39, SS40, SS41 and the explorations
  page).
  Weighed: right; it is a privileged hole in the block that is hard to make safe, clients of this kind (Mullvad) ask the
  user to lift the block for a portal, and nobody has asked for it yet.
- q166: the toast when Launch at sign-in goes off while the switch is on stays as drawn (NS26, NP40), but «Show» moves
  the real focus to the switch's row, with the focus ring the pages already have, not F19's «found» highlight (NS27,
  NP41); flow R's step 4 (the own-traffic toast) moves to the focus ring too, so a row is pointed at one way.
  Weighed: right; the «found» highlight was not invented here (flow R uses it), but two ways to point at a row are one
  too many, and moving focus also reaches a screen reader. NS25's dialog adds a line saying Glitch also starts at
  sign-in (the coordinator's recommendation; the person chose «with changes» without turning it down).
