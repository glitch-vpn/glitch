# B-0600: On the phone the status bar's strip is the page's black, not the top bar's colour

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-30, the person, on the phone after B-0579's walk
Related: B-0579

## What happens

The app draws under the system bars (`drawUnderSystemBars`, `lib/app/system_bars.dart`). On the phone
the strip under the status bar — the clock, notifications, settings icons — shows the page's
background (black in the dark theme) above the top bar, so the top bar reads as a band floating below
a black strip.

## What should happen

The status bar's strip is the top bar's colour, as the design's phone frames draw it (SM1 and the
other SM frames: the 9:41 row sits on the top bar's surface), in every theme, with the status bar's
icons in the matching brightness.

## How to see it

The phone (d3c7fce1), any screen with the top bar, dark theme; a Marionette screenshot shows the strip
in the page's `bg` above the top bar's surface (`phone_03c_home_orbit_idle.png` from B-0579's walk, in a
light theme).

## Done

The phone's status bar strip is the top bar's surface wherever the top bar is drawn, with the icons'
brightness to match; `GlitchStatusBar` owns the status bar's style for the shell and the pushed
screens. Pinned by `shell_top_bar_status_bar_mobile_{dark,light}` and a widget test in
`test/app/system_bars_test.dart`; seen on the phone in the dark theme. The whole suite passed at the
merge (7185 tests).

## Cost

One builder in two rounds, about 130k tokens; one phone install.
