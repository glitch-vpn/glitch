# B-0605: A Home without the mascot: Play in the bottom bar, the server list on the page

Domain: design, app-ui, copy, data
Kind: idea
Weight: gets in the way
Found: 2026-12-01, the person
Related: B-0478, B-0597

## What happens

Home is built around the mascot as Connect, with the server choice behind a button and a sheet or a
drawer. People coming from Happ or INCY expect a Home that is the server list with a connect button.

## What should happen

The person, 2026-12-01: an alternative Home, switched on in Settings, for the phone, the desktop's
Standard mode and the tablet in portrait. It runs beside the milestones and does not move them.

- **Play in the bottom bar.** A round Play button stands beside the bottom bar's pill and connects; while
  connected it shows Pause (the person's sketches: green Play when disconnected, yellow Pause when
  connected; on a narrow screen the button floats above the bar at its right end).
- **Connect and the server button go.** The mascot (or the Orbit) and the select-server button are
  hidden; the connection status and the chosen server's name move to the very top of the page.
- **The server list is on the page.** Two ways, the first tried first:
  1. the TV Home's servers part (the providers' shelf, the countries and the servers) adapted to a narrow
     screen — the app's own look, if it adapts;
  2. if it does not, «as Happ and INCY do»: each group is a collapsible bar in place of the sheet or the
     drawer, its servers drawn in a card.

The person: no data says people need every provider and server on Home, and a VPN is not about switching
servers all the time, but an alternative Home is cheap for us and pleasant for those used to it.

## How to see it

The person's sketches of the bar: `bottom-bar-disconnected.png`, `bottom-bar-connected.png` and
`bottom-bar-disconnected-small-screen.png`, left in the checkout's root (not tracked).

## Notes

Design first, with the person shown both server-list ways if the first does not hold; then the copy for
the Settings choice (copywriter, approved by the person), the stored choice (data), and app-ui.

## The person's review of K42, 2026-12-01

Way 1 holds: the TV's servers part on the narrow page, its countries a strip of tabs over the servers. Two
things to redraw (q42): a provider's name is cut hard on the shelf's tiles, and on the desktop's Standard
window a shelf that scrolls sideways is poor under a mouse and a keyboard. A server row on the phone shows
the ★ only, and ping stays on the long press, as on the phone's Home (q43).

## The person's answers on the redrawn K42, 2026-12-01

In way 1 the phone chooses the provider in its head through a sheet (q44, C) and the desktop's Standard
window lists the providers as a tree with the open one's countries under it (q45, A). Connected shows Stop,
not Pause, and the button's every state and its look are to be worked out (q47). Which way is built is
open: q46 reads way 2, while in the conversation the person leaned to way 1. Search goes into Home: on the
phone inside the chosen provider, never across the others from under its head; on the desktop at the top
of the providers' column, across every server. Where the Home is first offered goes to a first-run
stepper, to be discussed (q48).

## Approved on the redrawn K42, 2026-12-01

Search in way 1 as drawn (q49): LM14, LM15, LM20–LM22, LS4, LS8, LS9. The Play/Stop button's look B
«Lens», the state's tint under the contour and the glyph (q52). A tap on Stop while connecting stops the
attempt, and Connect does the same on every look (q53, B-0610).

Way 1 is built (q54, 2026-12-01): the provider chosen in the head on the phone (C), the providers' tree on
the desktop (A), the search as approved. Way 2 is rejected. Where the Home is first offered moves to the
first-run stepper (B-0611).

The narrow screen stays as drawn (q58). The English and Russian copy is approved with the Settings row's
description (q59). The tablet in portrait is to use the full width, not the phone's 500 column (q57).

The tablet in portrait takes the full width with the countries as a column beside the servers (q60, LB1).
The Settings row has a title alone: the title already says the server choice changes (q61).

## Done

Design aca91c37 to 7f958504; the stored choice, the copy and the phone 465d61015; the desktop's Standard window
and the tablet in portrait 5352ee7ef; the pointer row's right click fd1826bf. Settings › Interface (General on
the desktop) holds «Server list on Home» wherever it applies: the phone, an upright phone-shell tablet and
the desktop's Standard window; never Advanced, the TV or the tablet's shell. Home is then the provider in
its head with «Choose a provider» and the search across every server, the search inside the provider, Auto,
the countries as a strip on the phone and a column on the tablet, and the desktop's providers' tree with
Ctrl+F; the Play/Stop button in look B stands by the bar (over it where they do not fit, still across tabs)
or at the desktop's status, and Stop ends a connect. «Reconnecting» reads `VpnStats.linkUp`. Walked on the
phone (with core v0.2.35), on Windows and on the tablet emulator in portrait. The whole suite passed at each
merge (7494 tests at the last). Left: «Reconnecting» shows about a minute after a cut, because the core is
slow to call a link lost (B-0616); a narrow phone shows the provider's expiry where traffic does not fit;
the desktop row's options open anchored on the row, not at the pointer.

## Cost

Eight design runs, one copy run in two steps, one data run, two builder stages with four fix rounds and a history repair, six reviews, three walks.
