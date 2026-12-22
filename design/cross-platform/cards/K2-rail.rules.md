# K2 · Rail — rules under the card

## Rail — desktop

- Width 56, the full height under the window header; surface fill, a border on the right, no blur; padding 8.
- That border and the window header's (K1) cross at the content's corner (#904). The proposals for the corner, none chosen yet, are played in
  `design/explorations/904-content-corner.html`.
- What it holds, by mode: advanced has three — home, mobiledata_arrows (Info), settings; simple has two — home and settings.
  Simple has no info screen of its own: connection details are Details in the status bar, support is Settings › About ›
  Support. Opening simple from Info lands on home.
- Windows, while «Wi-Fi hotspot» is on in Settings › Connection (K15, B-0486): before settings, a hotspot item
  wifi_tethering, tip «Wi-Fi hotspot» (K37), in both depths and in every connection mode: the hotspot runs in a proxy
  mode too, and its screen is where it is turned off and watched (the person, 2026-11-17). Settings stays last. Turn
  the switch off, and the item goes. A missing Wi-Fi adapter does not hide it: the screen says why
  the hotspot did not start (K37). Rejected: the item always (a hotspot is rare, and an empty «turn it
  on in settings» screen would take a rail slot for everyone); the item after settings (settings is always last on the rail).
- Items are 40 squares, radius 8, 8 apart, icon 24. The active one is a surface2 fill and an accent-green icon; an inactive one
  is an fg icon with no fill; neither has a ring.
- The rail does not expand: items have no labels, and the width stays 56.
- At the bottom, inset 8, centred — the quick-theme-toggler.

## quick-theme-toggler

- 40 × 40, a border stroke, radius 8, icon 24.
- It shows the theme it will switch to: enable-light — main-dark-theme fill and light_mode, enable-dark — main-light-theme fill and
  dark_mode. Those two colours do not follow the active theme.

## Mobile navigation

- On mobile the rail is the F5 bottom navigation (UI-kit), in a container of 120 with padding 32 / 16.
- Three items — the same jobs as the advanced rail: home (active, label Home), mobiledata_arrows, settings.
  On the phone, mode only changes how deep Routing goes (DNS is part of it) and the CONNECTION rows, so there are always three.
  The hard_drive item stays hidden.
