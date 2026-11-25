# The shell: rail, status and phone home layout

Part of the `glitch-design-system` skill; read `../SKILL.md` first. The pages win over this digest.

**Phone home layout** (SM1, SM2, SM6, SM7, SM9; `design/cross-platform/screens-server-selection.jsx`). The
select column hangs from the bottom of the body, `MOBILE_COLUMN_BOTTOM` = 10 above the navigation's
120 container, and is `MOBILE_COLUMN` 370 wide (390 less 10 on each side): the F5 select-server-btn,
56, 361 wide and centred, and — only when the selected server's provider has a subscription — the K4
status bar `mobile-refill` 8 under it, 370 × 32. With the bar the bar's bottom stands at frame y 714
(bar 682–714, button 618–674); without one (an own server, SM6 and SM7) nothing is reserved for it and
the button's bottom stands at 714 (button 658–714). The mascot and K9 centre in the body above the
column. The K4 status bar is drawn only with a subscription: not for an own server, and not on the
empty home (K3).


Shell cards, from flow S's K-card rules:


- **K2 rail:** 56 wide, full height under the window header, padding 8; `surface`, a `border` line at
  the right, no blur. Advanced has three destinations (home, `mobiledata_arrows` Info, settings), simple
  two (home, settings; simple has no Info screen, a move to simple from Info opens home). On Windows, while the Wi-Fi hotspot's switch is on (K15), one more item, `wifi_tethering`, stands before settings (K37, flow H): three in simple, four in advanced. Items are 40
  squares, radius 8, 8 apart, icon 24; active — a `surface2` fill and the icon `accent-green`, inactive
  — the icon `fg`; no ring. The rail does not expand: no labels, always 56. At the bottom, 8 in, centred, the
  quick-theme-toggler: 40 × 40, a `border` ring, radius 8, icon 24; it shows the theme it switches to
  (`enable-light`: `main-dark-theme` and `light_mode`; `enable-dark`: `main-light-theme` and
  `dark_mode`; those two colours do not depend on the active theme). On the phone the F5 bottom
  navigation stands in a 120 container instead, always three items.
- **K9 status:** desktop simple — under the mascot, centred: the status in body-s `muted-fg`, 8 under
  it the server's name in headline 20/28 `fg`; mobile — «Connected» in body-s `muted-fg`, 8 on the
  timer code-s `accent-green`, 8 under it the name in headline, 8 under that the traffic in code-s
  `strong-muted` (`arrow_downward` 12 and the value, 24, `arrow_upward` 12 and the value). The status
  is `home.status`: Not connected · Connecting · Connected · Error; an error is `danger`. On desktop
  the session duration is in the K4 bar, not under the mascot. In a proxy mode the line leads with the mode's word in `strong-muted`, and while connected the proxy's address (an F1 link · code) takes the place of «Connected»; without a connection one phrase, «Proxy not running» (Flow S, step 12). Without a connection the name line (28)
  and the traffic line (16) stay empty so nothing jumps. Connecting, connected and an error after
  connecting name the selected or connected server as the list does («Amsterdam 1»); the flag and a
  separator after it are gone, the country reads from the flag; the user's place is not written (that
  would need an IP geolocation request outside the tunnel). Under a balancer (Auto) it is the pool,
  «Balancing across 30 servers» (`connectionInfo.live.balancing`), until the core names the node; after
  that, the node's name. One headline line; a long name takes an ellipsis (F7). **Start** (`collecting`):
  after launch, until the core's first status, the line is «Collecting information» in body-s `muted-fg` and
  three dots after it; the name and traffic lines are empty, as without a connection. The dots stand in a
  slot of three dots' width, so the centred line never moves, and come in one by one — none, one, two,
  three — 0.3s a step, a 1.2s cycle (`st-dot1…3`); with reduced motion all three stand still. There is no
  loader on the home: the saved servers set the layout, so the mascot appears in its place and does not
  move; while collecting it is at rest at 60 % and not pressable, with the first status it takes its F4
  state at 100 % (SM9).
