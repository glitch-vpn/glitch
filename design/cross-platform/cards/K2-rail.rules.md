# K2 · Rail — rules under the card
Status: approved 2026-12-22 #904

## Rail — desktop

- Width 56, the full height under the window header; surface fill, no line on the right, no blur; padding 8.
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

## The shell and the content's panel — desktop

- The window header (K1), the rail and, in Standard, the status bar (K4) are one surface with no line between them or towards the
  content. The content is a bg panel on it, told from the shell by its surface alone (#904, the person, 2026-12-22: the
  lines crossed at the content's corner, and the corner was square in an interface that is rounded everywhere).
- The panel's corner is rounded at --round-dialog, 16, where two of the shell's parts meet: the top left in every window, and the
  bottom left where the status bar stands under the content. The others run square to the window's edge. A window with no
  rail (the first run, K44) has no corner to round.
- The content stands 16 (--spacing-md) from the panel's top and from its left, on every screen of both modes, and 16 from the right:
  beside a round corner two different insets show (the person, 2026-12-22, on 20 against 12). Under a
  tab strip the page's first block keeps the 24 between sections.
- What stands otherwise: Standard's Home and the empty Home, centred in the panel; the advanced Home's details column, which has
  its own 16 (K5). Info's connection strip is 48, so its line of text is 16 under the header (K22).
- Lines inside the content (the advanced Home's column, the groups' column, Info's strips) end at the panel's edge.
- Content that scrolls over the status bar fades into bg, 36, while there is more below, and is whole at its end: a surface card cut
  by a surface bar with no line between them reads as one with it. A page with no strip over it (K37) fades the same way
  under the header once it is scrolled. In Advanced the content is cut by the window's edge, with no fade.
- A drawer (F12) fills the panel: its scrim is cut by the panel's corners, and its own line, on the left, goes on along the
  header, and along the status bar in Standard, since the drawer's surface is the shell's.
- Rejected: one line along the panel, turning with its corner; the shell on surface2, a step darker, with no lines; radius 8
  and 12 — played in `design/explorations/904-content-corner.html`. An inset of 12, the servers table's alone:
  the tabs, Home with Play and the details column already stood 16 under the header. Of 24, the settings' side: it takes 12 of the
  advanced Home's height and narrows its table, and 8 more of every page's height.

## quick-theme-toggler

- 40 × 40, a border stroke, radius 8, icon 24.
- It shows the theme it will switch to: enable-light — main-dark-theme fill and light_mode, enable-dark — main-light-theme fill and
  dark_mode. Those two colours do not follow the active theme.

## Mobile navigation

- On mobile the rail is the F5 bottom navigation (UI-kit), in a container of 120 with padding 32 / 16.
- Three items — the same jobs as the advanced rail: home (active, label Home), mobiledata_arrows, settings.
  On the phone, mode only changes how deep Routing goes (DNS is part of it) and the CONNECTION rows, so there are always three.
  The hard_drive item stays hidden.
