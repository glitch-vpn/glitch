# Android TV (K32–K35; flow T)

Part of the `glitch-design-system` skill; read `../SKILL.md` first. The pages win over this digest.

The K33 pool pane owns the order of the heading, Auto and its actions. Frames supply the pool,
its available actions and their state. TV81–TV83 and K39 show the control layout.

**Flow T — Android TV.** Cards K32–K35 in `design/cross-platform/cards/` — `K32-tv-shell.jsx` with `K32-tv-focus.jsx` (the focus choice's record), `K33-tv-home.jsx` with `K33-tv-home-shelf.jsx`, `-servers.jsx` and `-provider.jsx`, `K34-tv-link.jsx`, `K35-tv-settings.jsx`, each card's rules in its `.rules.md` beside it — on `system/tv-stage.jsx` (the stage, the focus, the density) and `data/tv-samples.js` (the sample data); frames `TV1`–`TV93` and `TV104`–`TV113` in
`screens/T-tv-home.jsx`, `T-tv-servers.jsx`, `T-tv-link.jsx`, `T-tv-settings.jsx`, `T-tv-inspector.jsx` and `T-tv-focus.jsx`, flow N's
`TV40`, `TV41` and `TV165` in `screens/N-tv-settings.jsx`; the step
rules and every frame's label are `design/cross-platform/flows/flow-T.js`. TV is a v1 target (B-0469). K33's servers part is also reused by Home with Play (K42, `areas/servers.md`) at three more densities in `DENSITY` (`system/tv-stage.jsx`): `phone` (touch in a phone's column: the ★ alone in a row, ping in the long press's menu; `TvPaneHead`'s actions as 32 icon-buttons 16 apart), `portrait` (the phone's page in the tablet's portrait column, ★ and ping kept) and `pointer` (the TV's density at 1:1 under a mouse). Everything is
drawn on a 960 × 540 dp canvas (1920 × 1080 at xhdpi; the person's stick is 1280 × 720 at 213 dpi), inside a
safe area of 48 dp at the sides and 27 dp above and below, from the app's own components: the stage is the
desktop's scope of the tokens at ×1.25, with no pointer and no touch. On every screen there is one focus,
visible, never lost; Back goes one level up and on Home asks; every screen below a page shows in its band the
back button with the name of the page it leads to. The D-pad order is written over every frame (the label of
each TV frame ends with it). Where a choice between real options was made, the chosen and the rejected are
named in the rules of K32–K35.

| row | frames | cards |
|---|---|---|
| shell and Home | TV1–TV7 | K32, K33 |
| Home in Reduce motion, the still mascot | TV114–TV118 (TV114 idle, TV115 connecting, TV116 connected, TV117 error, each with the D-pad on the mascot; TV118 the D-pad in the list: the mascot without a ring; approved 2026-12-02, B-0618) | K40, K33 |
| Home with Power Comet and the still wordmark | TV87–TV92 (TV87 idle, TV88 connecting, TV89 connected, TV90 error, each with the D-pad on the button; TV91 the D-pad on a tile, TV92 in the list: the button at rest without a ring) | K40, K33 |
| provider and server on Home | TV8–TV17, TV34, TV35 (ten subscriptions and more), TV59 (a long name under the D-pad), TV73–TV75 (unfocused list and end), TV81–TV83 (localized shelf and pool actions beside Auto) | K33, K32 |
| options and delete | TV50–TV58 | K33 |
| edit an own server's config (B-0691, approved 2026-12-09) | TV162–TV164 (a screen under Home that waits for the new config from another device; no editor on a TV) | K33, K7 |
| a subscription's details | TV63–TV65 | K33 |
| the focus at the main column's edges | TV104 (the first tile), TV105 (the last, Add) | K32 |
| link with a device and adding a config | TV18–TV22, TV49, TV29, TV30, TV33, TV69–TV72 (no network, a device being served), TV84–TV86 (step 4 added subscription, outside link confirmation) | K34 (the back band: K32) |
| Settings, diagnostics and Info | TV23–TV28, TV106, TV107 (App theme and Routing mode in place), TV31, TV32, TV36–TV39, TV44–TV48 (the typing overlay, TV45–TV48), TV60–TV62, TV67, TV68 (split tunnelling), TV66 (TLS fingerprint; the whole Connection section is flow G's TV158), TV93 (Interface with Reduce motion on) | K35 (the back band: K32; the overlay: K34) |

- **K32 scale and grid:** a TV has no pointer and no touch, so the stage is the desktop scope of the
  tokens (`--control` 32, list row 48, F19 row 40) times 1.25 (`TV_SCALE`): body 14 reads as 17.5 dp, a 48
  row is 60 dp. No new size: the cards' components stand on the screen as they are. Everything to be seen
  stands in the safe area; beyond it only a scrim and the cut tile of the shelf, which runs to the screen's
  edge as a streaming app's row does. Every page is one grid: the lead column, 244, at the left and the
  main column at the right, 24 between them. The lead holds, from the top, the logo and under it the
  navigation, both centred on the column's axis (the mascot's), then what is the page's own: the mascot on
  Home, the sections in Settings, the Logs and Routing Inspector rows in Info. Main starts at the top of the
  safe area: the shelf, the section's rows, the connection card. The navigation stands in one place on every
  page; ← from main always lands in the lead. Not drawn, for the build: Flutter on a TV takes the system's
  `devicePixelRatio` (2.0 at 1080p, 1.33 on a stick), `TV_SCALE` is a logical enlargement over it.
- **K32 focus (the person's choice, 2026-12-01, B-0592):** one on screen, never lost: after any action it is on a live
  element of the same screen (a closed screen — on the element that opened it). The ring is the F1 ring (the `focus`
  token, `strong-muted` in every theme) `--focus-width` = 2 thick, 2.5 dp, **flush** on the element's edge and outside it
  (offset 0, `TV_FOCUS_LOOK` in `system/tv-stage.jsx`): between the ring and the text lies the row's or tile's own
  padding, 12. A row or tile in focus also lifts its fill one step (`surface2`), so focus reads twice. **Only the shelf's
  tile grows**, to 1.04 (172 × 72 → 179 × 75) over the gap, the neighbours staying put; the scale comes and goes over 200
  ms on the shared curve with the ring, and not at all under Reduce motion (K40) or with the system animations off.
  Rows, buttons, segments, the navigation and the power button do not scale. Every scroller is inset by 6
  (`FOCUS_ROOM`), which holds the ring (2) and the tile's growth (3.4 at the side, 1.4 above and below): the ring is
  never cut — TV104 (the first tile at the main column's left edge) and TV105 (the last, Add, at its right edge, where the
  row's clip runs on to the screen's edge) show it whole. Power Comet's ring keeps 2 clear of its
  round contour (`--focus-offset-round`): flush, it would read as a thicker contour. The mascot's ring is 2 too, in its
  `bg` band (below). The record under K32's specimens (`cards/K32-tv-focus.jsx`) keeps the looks compared: rejected A
  (the old 3 ring 2 clear: the gap over the `surface2` fill read as a second contour, and 3.75 dp is heavier than Google
  TV's 3 dp border), C (flush, 3, everything at 1.04: a full-width row overflows the column's clip at both ends, a
  button overlaps its neighbour, constant motion along the D-pad), D (flush, 2, no scale: the card's growth the person
  noticed on Google TV is missing), the scales 1.06 and 1.1 (the edge crops: 7.2 and 10.6 against the clip's 6), a fill in
  place of the ring as Google TV's settings rows (ping, protocol and flag colours lose contrast on a light plate), a
  1.05 scale on everything as Leanback (rows of different widths breathe).
  The ring is `strong-muted`, neutral, not `accent-blue-fg` (decided with the person after a review on the stick,
  2026-11-16): with the VPN off the blue ring lay round the visor's blue frame (`brand-blue`) and the focus did not read.
  `strong-muted`, not `fg` — the person, 2026-11-17: the ring is a tone lighter than the text of a row or tile and does
  not argue with it, and on the focused row's `surface2` and an open tile's `surface3` it is at least 8:1 in every theme.
  Rejected: a blue ring with a `bg` gap; a ring in the colour of the current state's frame. The mascot: the ring follows
  the visor's shape (F4 focus) and stands in F4's `bg` band, 2 inside and 2 outside (2.5 dp), so it reads on the dark
  theme's connected dog, whose live art is `fg` (TV4) and stays `fg`; the visor is the button. A remote has no hover, so
  the mascot's focus on the TV takes F4's hover with the ring: the frame cycles `brand-blue` → gold → pink → green over 3s
  while the focus stands on it, and the label gives a glitch shadow, 0.3s, as the focus arrives. The cycle is the only
  motion of the focus on Home at rest. Rejected: the label's glitch on a loop; the visor's ring thicker than the rest (two
  widths for one focus). On the tablet (K36) there is no focus; with a keyboard, the ring alone. The navigation: the ring
  round the item, and the item in focus names itself (F5 focus). A button and an icon-btn: the F1 ring, flush. Lists keep
  8 between rows. Rejected: a ring on the row's edge from inside (it presses on the text).
- **K32 navigation:** the F5 pill in the lead column, centred under the logo and over the mascot, so the
  logo, the navigation and the mascot stand on one axis. Main gives nothing to the navigation: the shelf
  starts at the top, and on Home at rest (TV1, TV4, TV8) Auto and two servers show whole under the head. In
  the lead the pill names one item (F5 `labelFollowsFocus`): at rest the active one; while the D-pad is in
  the pill, the one in focus, with the ring, and the active one keeps the blue fill and the glyph. So the
  pill is no wider than one label: 164 + the label, the longest «Настройки» about 230; lead 244 (was 200),
  main about 423; two labels at once would give about 280. The pill is lower than the visor: F5 `compact`
  — 40 (50 dp), padding 4, item 32, icon 20, label label-s (15 dp); the mascot's visor at D 140 is 59 (74
  dp). The height the pill gave back went to the mascot: D 140 (was 128). Rejected: a 44 pill with padding 6
  (the item's ring still lies on its edge, and it is taller); an item 28 with an icon 16 (small from three
  metres). D-pad: from the mascot ↑ to the pill (the active item), ↓ from the pill to the mascot; ←→ along the
  items; → from the last item to the shelf (the open tile); ↑ from the shelf to the pill; ← from the first
  tile to the mascot. On Settings and Info ↑ from the first section or lead row and from the first main row
  to the pill. OK or ↓ — to the page. Rejected: a smaller pill in the old place over main (a 40 pill frees
  16, a server row needs 56: the extra row does not fit, and the logo still is not on the mascot's axis);
  a rail that expands into labels, Leanback's side menu (an extra panel and a scrim for three items); three
  buttons without labels (a glyph without a word does not read from three metres).
- **K32 leaving a screen:** the back button in the screen's band. The pages (Home, Info, Settings) are the
  navigation's tabs; everything that opens from them (the ways to add, the link, Logs, Inspector, split
  tunnelling, the licences, the diagnostics steps) is a screen — but a setting's choice, which opens in place in its section (K35) — and its band keeps the page's places: where
  the page has the logo — the back button, an F1 secondary with `arrow_back` and the name of the page Back
  leads to («Info», «Settings», «Home»), at the lead's left edge; at the start of main — the screen's
  title in display; at the right — the screen's actions (Send, Stop). Going down a level the band changes
  what it says, not where: «where am I» is the title, «how up» the word on the button. The band does not
  leave with the list. The remote: a screen opens with focus on the content, not on the back button; ↑ from
  the top of the content goes to the back button, → along the actions. OK on it is the remote's Back (and
  asks «Stop adding?» or «Discard the report?» the same). The link screens have no Cancel of their own:
  its place is the back button, and when nothing is left to choose the focus stands on it (TV19, TV29,
  TV30). The name is a short page name that fits the lead's 244, about 20 Cyrillic characters: the
  copywriter gives a short form («Добавление» for «Добавить конфигурацию»). Rejected: breadcrumbs with
  focus on each (a TV is three deep at most, each crumb is an extra D-pad stop, and «Settings › About ›
  Diagnostics» does not fit in German); the F5 navigation kept on screens (it answers «which tab», not «how
  up»: on Logs Info would be active, the exit would read as a tab change, and 56 of height would go from
  the list); a lone `arrow_back` icon-btn without a word; a «Back» hint at the screen's foot (it does not
  take focus and speaks of a key the person has not found).
- **K32 Back and the remote:** Back is one level up, always. On Home the chain is one: from the list, the
  countries column, Auto and its actions — to the shelf (the strip unfolds, focus on the open tile, the list from
  its start, TV8); from the shelf — to the mascot; from the mascot — the dialog. The navigation is not in
  the chain: it chooses a page, not a level of Home; Back from it goes to the mascot. In Settings and Info:
  from main to the section or lead row, from there to the navigation, from it Home on the mascot; from a
  screen to where it was opened, with focus on what opened it; the band's back button does the same. From
  the mascot on Home Back opens F13 «Exit Glitch?»: Cancel (the default focus) and Exit, body «The VPN
  stays on.» when the tunnel is up. A second Back in a row is Cancel (TV7). OK is the main action. While connecting (approved
  2026-12-03, q82, B-0610): OK on Connect stops the attempt; Back climbs as always — from the mascot the exit dialog, body
  «The VPN stays on.», the attempt going on without the app (TV3, TV88, TV115, TV126, TV127). Rejected: Back as cancel (two
  meanings for one key on one element, by state).
  Play/Pause is Ping all of the open tile; CH+ and CH− (⏩ ⏪) are the next and previous country. What is done to a
  row often stands in it as buttons (★, ping); the rest, which the phone does to its own server and to a provider,
  is in the menu that a long OK on the row or tile opens, and the remote's Menu key where it has one (K33,
  «Options and delete»). There is no visible ⋮ on the TV. The D-pad order is written over every frame.
- **K32 a long name (the person's review, 2026-11-19; TV59):** a name that a row or a tile cuts with an ellipsis
  runs while the D-pad stands on it: 1 s after the focus arrives the text moves left at the speed of Android's
  TextView marquee (30 dp/s) to its end, stands there 1.5 s, returns to the start in 300 ms on the shared curve,
  waits 1 s and runs again, until the focus has left. When the focus leaves, the name stands at the start with its
  ellipsis. While the name runs there is no ellipsis: the hidden edge fades into the fill under it over 12, on the
  side where the text is hidden. A name that fits, and rows not in focus, do not move: they have the ellipsis.
  Where: the name of a server in its row, the server's name under the mascot on Home (while the D-pad is on the
  mascot), a data-derived tile name on the shelf, the open tile's head. The head writes the
  name in two lines and cuts only after the second; then its second line runs — the rest of the name in one line —
  while the D-pad is on either pool action and the first line stands. One name runs on the screen: the one
  the D-pad is on — a focused tile runs, the head under it stands; while the D-pad is on the mascot, the name under it
  runs and the shelf and list stand still. The strip of names (`TvShelfStrip`) does not run:
  it has no focus. With the system animations off (Remove animations, duration scale 0) nothing runs: the
  ellipsis, as at rest. The dashed line with an arrow under a name in the frame is the page's marker, not the TV's.
  Rejected: a run at once with the focus (the D-pad passes over rows, and each would twitch on the way); a run
  there and back at the same speed (text moving backwards cannot be read, and there is twice the motion); a loop
  with a gap, as TextView's (the start and the end of the name are on screen together, it reads as two names); a
  return by a jump (the eye loses the start); wrapping the name in focus (the row grows and moves the list under the
  D-pad); a run of all the cut names in view (a screen of marquees).
- **K33 Home is one page:** at the left the hero: the logo and the navigation (K32), the mascot at D 140 and
  under it what it will connect or has connected: the status (K9's words, the timer in green when
  connected), the server's name in headline with its flag, the provider (`vpn_lock` 12 before it if the
  server chose Auto, as select-server-btn writes it), the traffic. In Reduce motion (K40, TV114–TV118, `HomeConnect`) the mascot is its still variant (F4 `still`, D 140), the focus ring on the visor in the `bg` band with the
  label's glitch shadow held still, no border cycle. With Power Comet (the Connect button setting, K43; TV87–TV92) the same place holds the
  medium power button (112, 140 dp, its sign 60 dp) in place of the mascot, with K9 4 under its box; the D-pad starts on it and the ring is
  F1's, 2, round and 2 clear of the contour, with nothing moving under focus (`areas/shell.md`). Only the mascot is pressable in the hero;
  there is no «Change» button: the choice is on the right, on the same page. At the right from the top of
  the safe area the shelf of tiles and under it the open tile: its head and its servers — at rest Auto and
  two servers, whole; no empty half, the list is always on the right. Focus at opening is on the mascot; ↓
  from the mascot goes to the server in force (the selected row of the open tile), → to the shelf. With no
  servers the one button «Add configuration» (the mascot is not focusable). Rejected: a separate choice
  screen (an extra click and Back); a bento of tiles of different sizes (providers have no pictures, a big
  tile adds nothing to name and ping); tiles for servers (★ and ping in a tile are harder to reach by D-pad
  than in a row, and 300 servers as tiles is two-dimensional scrolling).
- **K33 tiles:** the shelf is the providers as the categories of a channel app: Auto across all providers,
  Favourites, the providers by last use, and a «+» at the end (Add configuration, K34). A tile is 172 × 72,
  with 12 horizontal and 8 vertical padding, fill `surface`, and radius 12. The name is row-title, with K10's
  meta in K4's colour and the best ping at the right. Auto's scope caption can wrap to two lines. The shelf
  runs off the screen's edge into a fade: the cut tile shows there is more; under the
  shelf a thumb (see below). The tile the D-pad stands on opens its servers below at once, with no OK: the
  shelf is the list's tabs. ←→ along the shelf, ↓ into the list (to the row in force, else the first), OK =
  ↓. Tile states: rest `surface`; focus `surface2`, the flush ring and 1.04 (K32); open (focus went into its list) `surface3`;
  the provider of the choice in force — a `check` 16 at the end of its name. Auto across all providers
  opens one row Auto and nothing under it (#735). Favourites is a flat
  list of the favourites of all providers, the provider as the second line, with no countries column. Its Auto
  is pinned under the head with the ping button beside it (TV81). An empty Favourites is one line «No favourites» in body `muted-fg`, no
  illustration.
- **K33 many subscriptions (TV34, TV35):** chosen: one shelf of full-size tiles, however many there are.
  Beyond the key line — one and a half tiles from the left edge — the focus stands still and the row moves
  under it: the eye does not chase the ring, a cut tile shows on both sides of the focus, and at the ends the
  row stops and the focus reaches the edge. At the right the tiles run past the safe area to the screen's
  edge; at the left the cut tile goes into the fade. Under the shelf a thumb: the F2 thin side thumb, 4,
  `divider`, on a `surface2` track the width of the column — the shelf's length and the view's place at
  once, with no words to read or translate; drawn only when the shelf is longer than the column. Order by
  last use keeps the needed ones in front (the provider of the choice in force is the third tile, a long
  unused one at the end). Holding → runs the row by the remote's auto-repeat, and the servers under the
  shelf wait until the D-pad has stood 300 ms: a tile passed over opens and loads nothing. The row
  remembers its place: if focus left for the list or the mascot, the shelf stands where it was (TV17). A long
  provider name: one line with an ellipsis on the tile (F7), running while the D-pad is on it (K32, «A long
  name»). The head uses the full column for the name, with an ellipsis after its second line (TV82).
  Rejected: a second row of tiles (the list loses height, ↓ from the first row lands in the
  second, not the servers); small tiles with only a name (K10's meta, «traffic ended» and the term, which
  tell tiles apart, is lost, and 4 visible instead of 3 at ten subscriptions solves nothing); a «More» tile
  (a rare provider hides behind a screen and Back, while the order by use keeps frequent ones in front); a counter «4 of 10» (words and digits to read and translate; the
  thumb says it at once).
- **K33 head, row, favourite and ping:** the head shows the open tile's name and a line of facts 24 apart
  with no separators: K4's bar with figures, «Expires: …», «Updated at …». Below it, F1 icon buttons sit
  to the right of Auto (TV81–TV83). Each takes its own focus. Auto across providers offers «Update all» and
  «Ping all». Favourites and manual groups offer «Ping all». The server row is a K11 row, 48: the flag, the name over K8's protocol, the ping and two F1 ghost
  icon-btns — ★ favourite and `pulse` ping of this server (B-0471, B-0472). At rest their slots are empty,
  only a favourite has a filled ★ in `fg`; the row under the D-pad shows both buttons in `fg`. The ★ glyph
  is the state: not a favourite — the outline `star_outline`, a favourite — the filled `star`; colour does
  not carry it. → from the row goes to ★, another → to ping; OK on the row selects the server (with the
  tunnel up it reconnects), OK on ★ — into favourites and back at once, no toast; OK on ping — a loader in the
  button, the number in the ping slot is refreshed. Outline versus fill, not colour: from three metres «the
  same star in `muted-fg`» cannot be told from an inactive button, and outline against fill reads without
  colour (the person's decision; the glyph `star_outline` stands in the font beside `star`).
- **K33 a long list, chosen and connected:** a subscription of hundreds of servers is split by country;
  countries and servers by best ping. At the left of the servers the countries column: a flag and a name
  (readable from a sofa; ISO codes are not). ↑↓ along the column turn the list to the country at once, →
  enters the country on its first server, ← from the list goes to the country in view. The country in view
  is `surface3`, its name `fg`, the others `strong-muted`. In the list a country has a quiet head
  (overline and a number) that takes no focus; the head of the country in view holds at the top of the list
  while its rows move under it. CH± is the next country. A provider in one country has no column.
  **Auto of the provider** (TV82): the single-line Auto and its separate actions are pinned under the head,
  over the countries column and servers. The choice in force stays visible as the list scrolls. ↓ from the
  shelf reaches Auto; → and ← move between it and the actions. ↓ enters the list and folds the shelf.
  ↑ from the start of the list returns to Auto and expands the shelf. ↑ from Auto or an action returns to
  the open tile. There is no Auto per country: the model has no such
  pool (K10–K12 hold one Auto per provider), a country's best server is its first row anyway (the list is by
  ping), and an Auto in every country is an extra D-pad stop and a pool per country in the core. Rejected:
  Auto as the first row of the list (at the top it stands next to the first country and reads as its Auto,
  and with a country in view it goes up and vanishes); Auto as the column's first item «all countries» (the
  column scrolls and Auto selects — one column would do two things, and a folded column would show one more
  glyph without a name); Auto only over the servers' column (it again stands beside the first country).
  **The column folds** (the person's review): while the D-pad is in the servers (a row, its ★ or ping) the
  countries column folds to flags: 40 instead of 148, and the server rows take the width given (names and
  protocol are not cut). The flags stay where they are, the names fade: the width 200 ms on the shared
  curve, the names opacity 100 ms; with reduced motion the width jumps and the names crossfade 150 ms. To
  tell which flag is which country: the country in view stays under `surface3` and at the top of the list
  its head («NETHERLANDS 38») — the flag and the name stand side by side; to reach another flag, ← first —
  the column unfolds with the ring on the country in view (TV12). The column is unfolded all the rest of the
  time: D-pad in the column, on Auto or its actions, on the shelf, on the mascot (TV8, TV12, TV15, TV16).
  Rejected: the column disappearing entirely (deep in the list you cannot see where you are or that there is
  somewhere to go back to); ISO codes («NL») in the folded column (unreadable from the sofa); an unfolded
  column over the rows, as Leanback's side menu (it would cover the flags and names of the servers exactly
  when ↑↓ over countries scrolls the list and the eye is on it). The tablet (K36) does not fold: a finger
  has no focus, and a column that narrows under scrolling would take countries from under the next tap; the
  provider's pinned Auto is the tablet's too (TB3). **Ping all** (and Play/Pause) measures every server of
  the tile: the button becomes F1's stop, the ring gauge of the share measured, named «Stop ping, 1,800 of 4,241», and a loader stands in the ping slot of
  those not yet measured until each one's result lands. OK on the stop (or Play/Pause) ends the run and the focus stays on the button; the servers not
  reached keep what they showed before (K8 «Ping all runs», a proposal, #725; TV15). The list is not
  re-sorted during or after: the row under focus does not move. **Update** — a loader in the button,
  «Updating…» in the head's second line; an error is a permanent F5 warning under the head (a toast without an action has nothing to press, and
  would go while the person looks for it; a toast with an action on a TV takes the focus and stays until OK or Back, K35, TV44), focus stays on Update. An empty provider is K3's empty state with no
  button of its own: the refresh icon button stands above it and holds the focus (TV17). **Where am I in a long list.**
  Chosen: the shelf does not disappear, it folds into a strip of names (`TvShelfStrip`): 32, a tab is the
  tile's name (Auto and Favourites their glyph), the open one `surface3` and `fg`, the others `surface` and
  `strong-muted`; the strip runs to the screen's edge into a fade as the shelf does. Deep in the list it
  shows which tile is open and among which, and that there is somewhere to go back to above. The strip has no
  focus of its own: ↑ from Auto or its actions lands on it and it unfolds into the shelf with the ring on the open
  tile (TV8); Back from anywhere in the list does the same. The price is one row deep in the list: under the
  strip the pinned Auto and three servers instead of four; at rest (the shelf unfolded) nothing changes
  (TV9, TV12, TV14, TV15, TV16). Rejected: a compact sticky head with «‹ Example VPN» that takes focus (the
  head already stands over the list with the whole name, and a «to the shelf» button is an extra D-pad stop
  between the list and the shelf and says only «up», not «among what»); a shelf that goes away entirely, as
  it was (deep in the list the person does not see where they came from, and reads the state of Home as a
  separate screen with no exit); a full-height shelf always (52 more of height, one more row, and deep in
  the list too); a hint «↑ Providers» at the bottom (it takes no focus and speaks of a remote key). **Three
  marks:** the ring is focus; `surface3` is the choice that will run (as a selected row everywhere; `check`
  only on its provider's tile); a green dot and «Connected» in the second line's place is the node the tunnel
  runs through (its protocol is in Info). Under Auto chosen and Amsterdam 1 connected, both are visible.
- **K33 options and delete (the person's review, 2026-11-19: «a server cannot be deleted on the TV»; a second round the
  same day; TV50–TV58):** the way in is a long OK. On a server of the user's own — a long OK on the row, and
  the remote's Menu key where it has one — opens the F18 menu at the row, as a long press does on the phone: under
  it, 8 from the row's right edge, and where the screen ends sooner, above it (TV50, TV51). The row stays lifted
  (`surface2`, its buttons showing) with no ring: the ring has gone into the menu. On a provider, a long OK on its
  tile opens the menu under the tile, left edge on it, over the head and the list (TV55); the tile is lifted the
  same way, with no ring. ↑↓ along the items, the item under the D-pad is `surface3` with the ring, OK chooses, Back
  closes and the ring returns to the row or tile. There is no visible ⋮ on the TV: not in a row, not at Auto, not in
  the head of the open tile. On a provider's server, at Auto, and on the Auto, Favourites, My own servers and «+»
  tiles a long OK opens nothing: a row is worked by its buttons, and a group is neither deleted nor renamed. The
  tablet (K36) keeps its ⋮ in the head: a finger has no focus that would replace it.
- **K33 what the menu holds:** an own server — Rename (the K34 typing overlay with the name), Edit config (approved 2026-12-09, B-0691: a screen under Home, TV162, that waits for the new config from another device, since a TV has no editor — flow S step 28), Share (a screen
  under Home: K29's code for a phone's camera and the whole link, with no Copy and no Share, which a TV has nowhere
  to put; the focus on the back button, TV58), Delete. A provider — Details (the subscription's details as a screen
  under Home, TV63–TV65, below) and Delete. A subscription is not renamed: its name is the provider's (B-0204).
  Account and Support do not carry over: they open a browser, and a TV has none. Delete is last, `danger-fg`.
  «Add to favourites» and «Check ping» in words, as in the phone's menu, are not repeated: their buttons stand
  in the same row.
- **K33 deleting:** Delete opens F13 in the app's words: «Delete server?» with the name in scope (TV52);
  «Delete provider?», «Its servers and routing group are deleted too.» and the name (TV56). The focus is on Cancel,
  as in TV7; Cancel and Back close the dialog, the ring returns to the row or tile. Delete deletes at once with no
  toast, a server as a provider: the confirmation with Cancel in focus is already there, and a toast with Undo on a TV
  would take the focus and cost one more Back after every delete (the person, 2026-11-19). Note the phone differs:
  there F13 is followed by the toast «Server deleted» with Undo (SM23, K11).
- **K33 where the focus lands:** at once, as the dialog closes. After a server — on the row that took its place,
  that is the next one (TV53); the last in the list deleted — on the row above it; the last in its country — on the
  first row of the next country. The last own server deleted — the My own servers tile leaves the shelf, the focus on
  the tile that took its place. After a provider — its tile leaves, the focus on the one that took its place, its
  servers already under the shelf (TV57); the last tile before «+» deleted — on the previous one, not on «+». The
  last configuration gone — the empty Home (K3) with Add configuration in focus (TV54, the same Home as TV6). A
  deleted provider of the choice in force: the choice that can no longer be reached is reset, as on the phone and the
  desktop.
- **K33 rejected for options:** a visible ⋮ in the row of an own server, at Auto and in the head of the open tile
  (the first drawing) — the person: on Android TV a long OK opens options, a platform convention, and ⋮ is one more
  D-pad stop in every row; the provider's menu at the head — the tile represents the provider; the toast «Server deleted» with Undo
  that held the focus (the first drawing) — the person: the confirmation is enough; Rename of a provider — B-0204;
  a «delete» button third in the row — a destructive action one press from ping, and Rename and Share need an entry
  anyway; an Edit mode of the list with × on rows — an extra state for a rare action; a side panel of options, as in
  Google TV — two or three items are not worth a container, and F18 is the options menu on every shell.
- **K33 a subscription's details (B-0469, 2026-11-23; TV63–TV65):** the way in is Details in a provider tile's menu
  (a long OK, TV55). A screen under Home (K32): «Home» in the band, the title the provider's name, as a licence's text
  is titled with its component (TV41); Back and «Home» return the ring to the tile. The content is AS12's:
  subscription, updates, routing profile, DNS; the same F19 value rows and the same words.
- **K33 details, two columns:** the lead holds what the subscription is, short and always in view: its address under
  the mask and the number of its servers; the D-pad does not go there. Main has what acts first, because a TV screen
  opens with the D-pad at the top: UPDATES — «Update» (an F1 secondary with its word, K32; a loader in the button;
  an error is TV16's warning under the block, the focus stays on the button, TV65) and Interval (K14's segments,
  ←→ choose at once, as on the phone). Under them ROUTING PROFILE and DNS, which are only read; their addresses wrap
  at their tokens and are never cut, so their length is the provider's and does not fit one screen. Therefore each
  of the two blocks is one D-pad stop for reading: the hover fill and the ring outside the block, the column
  scrolls to hold it whole (TV64), OK does nothing — as the licence's block of text (TV41).
- **K33 details, address and fingerprint:** the subscription's address is under the mask, with no show and no copy:
  a TV is a screen across a room and the address is the key to the subscription; there is nowhere to copy to.
  CONNECTION (the provider's TLS fingerprint) does not carry over: on the TV TLS fingerprint is the general setting
  alone, a row in Settings › Connection (K35, TV158, its choice in place TV66), with no choice per provider (the
  person, 2026-11-23); the one chosen for a provider on the phone does not move to the TV.
  Rejected: one column in main in the phone's order (Subscription, Updates, …) — the screen would open with the focus
  mid-page and an empty lead would stand under the back button; everything on one screen with no scroll — five
  sections of value rows at ×1.25 are taller than the safe area already with short addresses, and a long geo-file
  address (a GitHub release) takes two or three lines; every value row its own stop (as About in Android TV's
  settings) — nine presses where two suffice; no stops, scrolling «blind» — the focus on the screen would vanish
  (K32: one focus, always visible); a button to show the address — showing a key on a screen the whole room sees,
  for nothing: there is nowhere on a TV to put it.
- **K34 one link in both directions:** a TV has no keyboard, camera, clipboard or Share target, while the
  phone and the computer with Glitch have all four. The link is one (B-0473): the TV shows a code, the
  other device reads it and connects to the TV over the local network. Then one of two things goes along
  it: a config to the TV («Receive from phone or computer», K7 step 2.2 on the TV) or, from the TV, the
  diagnostics report (About), the logs or the Routing Inspector's connections (the «Send» button, the screen
  «Send to another device»). The code is a QR (K29, 200 → 250 dp, readable across a room) for the phone's
  camera, 8 under it «Scan with your phone's camera» (body `strong-muted`), and below that the address and a
  code of 6 characters for the device that types them, a computer or a phone. The typing device's step is the
  screen's own line at the left:
  «In Glitch on the other device, choose Send to TV and enter the address and code» when receiving (TV19, TV22),
  «…choose Receive from TV and enter the address and code» when sending (TV29, TV33), and under it «Same network
  on both devices». Below the code, how long is left: «Closes in 1:42». There is no Cancel of its own: the back button in the screen's band closes the
  link (K32), as Back does; while nothing is left to choose the focus stands on it. What arrives goes on by
  itself: a config to K7 step 2.2, a send to «Sent to …», focus on the back button. When the time runs out or
  three wrong codes are entered the code goes out: `timer_off` in the QR's place, the reason and «New code»
  in focus; a new code is a new port and code.
- **K34 no network (B-0551; TV69 receiving, TV70 sending — the same on the logs' and the connections' sending
  screens, TV33, TV36):** the TV has no address on its Wi-Fi or Ethernet, so there is nothing to listen on. The
  same card as the dead code's, in the QR's place: `wifi_off` 32, «No network connection» and 4 under it, in
  body `muted-fg`, what to do — «Connect the TV to Wi-Fi or Ethernet»; «New code» in focus tries again (OK opens
  it once a network is there; without one, the same card); ↑ — «Add configuration» (TV69) or «Diagnostics»
  (TV70) in the band; Back — the ways (TV69) or the diagnostics result (TV70). It used to read «Connection
  closed» at once, and the person did not learn the one thing they can fix. The glyph is `wifi_off`. Rejected:
  `lan` (it already means «TV not reached» on the phone, AM28 — two causes under one sign); `public_off` (it
  reads «no internet», and the link needs only the local network); listening by itself when the network
  returns (the listener opens only on the person's action, see security below); a hint with no reason or a
  reason with no hint (the reason says what is wrong, the hint what to do, and on a TV the person does not
  always know where).
- **K34 a device being served (B-0553; TV71 receiving, TV72 sending):** while a phone or a computer that proved
  the code is served, the listener pauses its lifetime, and «Closes in 1:42» used to jump back to «2:00» until
  TV21 or TV30. Instead the QR's square (200) takes a `surface` card, radius 12, in the place of the dead
  code's card: the F1 loader and, 12 under it, «Receiving from <name>» (`deviceLink.receivingFrom`) or «Sending
  to <name>» in body `strong-muted`, centred, balanced, as K38's receiving state on the phone; the name wraps
  and is cut with an ellipsis only after the third line. A peer that sent no name reads «Receiving from another
  device» and «Sending to another device» (RU «Получение с другого устройства», «Отправка на другое
  устройство»; the person, 2026-11-24): in the name's place, in the same line. The line under the QR and the
  address and code stand where they were, at 0.4: the code is spent, the listener takes one connection at a
  time. The countdown's line keeps its height, empty. Nothing in the column moves, and the one live thing on
  the screen is the card. The focus stays on the back button (OK closes the link and drops the transfer);
  when it has arrived the screen goes on by itself — to step 2.2 of K7 (TV21), or to TV30 on sending. Rejected:
  a «Receiving from …» line in the countdown's place (the column already reaches the safe area's foot, and the
  loader and a name in two lines would leave it); the same line on one line (a computer's name,
  «DESKTOP-4F7K2QX», would be cut in half); the QR dimmed under the card (its modules show through the
  text); the phone's or the computer's address under the name, as the TV's in K38 (that end proved the code from
  this very screen, who it is is settled by the code, and the name it calls itself); a frozen countdown (it
  reads as a failure).
- **K34 security (marked for review before code):** the listener opens only while the link screen is in
  view and only on the person's action: a random port on the address of the TV's Wi-Fi or Ethernet (not
  0.0.0.0 and not the tunnel's interface: its 10.0.0.2 is private too), 2 minutes. Connections are accepted
  one at a time, about 10 s for the handshake. Nothing listens in the background. No first-party address,
  cloud or relay; no mDNS announcement (rejected: it tells the whole network that a VPN client stands on
  the TV). One CPace (X25519) handshake, for the QR and for a typed code alike. The QR carries a `glitch://link/…` link — the
  direction, the address, the port and the same 6-character code
  (`glitch://link/to-listener/192.168.1.24:41873/K7QM2X`), with no separate key; the phone's camera opens it
  in the app, and the path `link/` tells it from a config's link. The code can be brute-forced only online:
  three wrong attempts close the listener. The code lives in memory until closing and is written nowhere.
  The link lives in the app, not in the core. The direction (a config here or a report from here) is part
  of the handshake, so the link has no commands. The length is checked by its prefix before the body is
  read, against the app's single ceiling for data. An incoming config goes through the same parsers as a
  paste, and the person sees it on the TV (K7 step 2.2) before anything is saved. What goes out is already
  cleaned: the K28 diagnostics report (no keys, UUIDs, subscription address, HWID), the logs and
  connections after RecordRedactor and «Hide app names» (K31). Nothing goes on from the other end without
  the person's action.
- **K34 what the phone and the computer need (drawn: K38):** the phone: «Send to TV» in adding a
  config (the address and the code, or the «Scan QR code» sheet, F20, which reads the TV's code; then a choice: a
  subscription or an own server, which goes) and «Receive from TV» (the same; a received report goes to K28's
  Save / Share container, logs to the K31 preview). The computer: the same two actions, with address and code
  fields (F2) and no camera, because a TV cannot read a computer's code. Both sides show which device they are
  linked with and do nothing without confirmation: what the phone received is saved or sent only by Save or
  Share. Drawn in K38 (B-0473): Send to TV is a step deeper than adding a config, AS21–AS26, AP16, AM24–AM26,
  AM29, AM31, AM34 (the scanner's AM27, AM28, AM33); Receive from TV is in Settings › About, DS6–DS8, DP4,
  DM6–DM9, DM11.
- **K34 ways to add a config:** TV18 opens from the «+» tile at the end of the shelf and the one button of
  the empty Home. F19 rows without descriptions, the label names the way itself: Receive from phone or
  computer (first, the fastest; the same words are the title of the link screens TV19, TV22), Import from
  file (the system file picker: storage or USB, a .txt with a link, .json, .conf, YAML; no network), Type a
  link (the typing overlay over TV18 with the F2 field «Config or subscription link» across the safe area's width,
  multi-line, and the system keyboard: TV20). A file that did not read is the second line of Import from file in `danger-fg` (TV49).
  The instruction on the link screen: under the QR «Scan with your phone's camera»; at the left the typing
  device's step «In Glitch on the other device, choose Send to TV and enter the address and code» (when
  sending from the TV, «…choose Receive from TV and enter the address and code»; a phone types the address and
  the code too, so the line does not say «on a computer») and under it «Same network on both devices»; a
  dead code reads «Code expired». Rejected: the typing device's step under the address and the code — in the column of
  232 it stands in four lines and pushes «Closes in» below the safe area; both steps at the left with no line
  under the QR — the camera and the QR are then far from the words about them. Rejected: a page over http from the TV for the phone's
  browser (no WebCrypto outside a secure context, the key would travel in the open); a cloud queue and a
  «code on a page» (a first-party endpoint); voice input (Google's service recognises the speech).
  **Step 4 on the TV (B-0574, TV84):** after a subscription is fetched, «Subscription added» opens in two columns like
  TV63: K7's summary and masked address (without show or copy) stay visible in lead, main scrolls TV63's Updates,
  Routing profile and DNS blocks, and Done stands at the band's right end holding the opening focus (as Send on TV28).
  Rejected: a single column in main with Done at the bottom (focusing Done scrolled the summary and address off the top
  with no stop above Update to scroll back).
  **Outside link on the TV (B-0574, TV85, TV86):** a `glitch://` subscription or server link opens «Add
  configuration» with Add at the band's right holding focus (after the entry input hold clears) and K7's confirmation in
  main adapted for TV: masked subscription without show or copy (TV85, as TV63), or Server facts without TLS
  fingerprint (TV86, general setting only on TV, TV66) as a reading stop when taller than the column.
- **K34 the typing overlay (the person, 2026-11-19; TV45–TV48, TV20):** a text field on the TV is typed in an
  overlay, not in its row: OK on a field's row dims the screen with the `overlay` scrim (as under F13) and stands
  the field with its label over the system keyboard (`TvSystemKeyboard`, the lower half: the system draws it, not the
  app). So wherever a TV has input: the check address in diagnostics (TV45, TV48), an own DNS server (TV46, TV47), a
  link or a config in adding (TV20), and the name in Rename (K33).
- **K34 the overlay's panel:** F13's card — `surface`, a `border` ring, radius 16, padding 24, no shadow. Width 560
  (700 dp): an address of up to about 55 characters of code 14 stands on one line. A link and a config (TV20) take
  the safe area's width, 691 (864 dp), about 70 characters a line: it is the longest thing typed on a TV, and the
  wider the line the fewer lines over the keyboard. The title is the field's label in the title role («Check
  addresses», «DNS server», «Config or subscription link»); 12 under it the F2 config field in focus (the `fg` ring
  and K32's focus ring, the caret) with its own message line: for DNS it is K19's formats line. The panel stands on
  the keyboard: its bottom 16 above the keyboard's top, and it grows upward by the field's lines of 20 (a link or a
  pasted config wraps at its tokens, F2) up to the safe area's top and no further; there the field gives way and
  scrolls inside, as the config editor at its container's limit, with a thin thumb, and shows its end, where the
  caret is (TV20). So the line being typed stands right over the keys and a new line does not move it. It was: the
  panel in the centre of the upper half — a growing panel grew both ways and the line with the caret moved with
  every new line. The row under the overlay keeps the stored value until Done or Save: the panel is a draft, not the
  value. There is no ring on the row under the scrim: one focus on the screen.
- **K34 the remote: Done, Back, Cancel and Save:** while the keyboard is on screen the D-pad is at it (its keys are the
  system's). Where the D-pad reaches the field (a keyboard with no grid of its own: the Google TV app on a phone,
  the ImeBridge), ← and → move the caret by a character; ↑ and ↓ lead nowhere. The keyboard's Done writes the value
  and closes the overlay. The first Back only hides the keyboard (Android TV's IME takes it) and loses nothing: the
  panel stands with what was typed, the field in the calm look of a filled one (the `strong-muted` ring, no caret),
  and 12 under it two F13 buttons: Cancel (F1 secondary) at the left and Save (F1 primary) at the right, equal
  width, gap 12 (TV48). The focus is on Save: the person typed in order to save, and OK does that at once. The
  panel's top stays where it was: the row of buttons takes the place where the keyboard was, nothing above moves.
  Without the keyboard the D-pad: ← → between Cancel and Save; ↑ from the buttons to the field, OK on the field
  brings the keyboard back (TV45 again, the buttons go); ↓ from the field to Save. Save writes as Done does. Cancel and
  the second Back close the overlay with no write: the stored value stays as it was; for the link in TV20 what was
  typed is not kept — nothing is written until Add (K7). The habitual Back that hides a keyboard erases nothing, and
  cancelling is explicit.
- **K34 after closing, empty and wrong:** the focus is on the row the field belongs to, with K32's ring. Done or Save on
  Custom applies the choice and returns, as any choice of TV39, to the DNS server row in Routing (with the tunnel up
  the toast TV44). Done or Save on a link that reads leads to K7 step 2.2 (TV21). Empty and wrong are the same under
  Done and Save. Empty: the field's placeholder in `muted-fg` (the link has none: the title already names the
  field), the caret, the message line. Done or Save on an empty check address removes the row, as saving in the list
  does (the focus on the next row or «Add address»); on an empty Custom it removes the saved own address, as an empty field does on the phone, and the choice stays as it was (the person, 2026-12-01, B-0525); on an empty link it is as Cancel. Wrong:
  the overlay does not close — the `danger` ring and the field's message in its line («Only http and https
  addresses are supported», «Not a DNS server address», «This link could not be read»); after Save the keyboard
  returns by itself and the panel is as after Done (TV47): the next thing needed is to correct it. Typing clears the
  error (F2). Rejected: the focus on Save after a refusal (a second OK would repeat it); the focus on the field with
  no keyboard (an extra OK before typing).
- **K34 rejected, and TV20:** typing in the list's own row (as it was) — the keyboard covers half the screen, the row
  goes under it or jumps, and the person does not see what is typed; a local web page with a QR for typing from a
  phone — a second listener in the LAN beside K34's link, in the open and with its own authorisation (K34
  already rejects an http page), and the Google TV app on a phone prints into the field where the TV's focus is
  anyway; the field straight on the scrim with no card — the screen's rows show through, two layers of text; a Done
  button in the panel with the keyboard up — a second D-pad stop beside the keyboard's own Done, which does the
  same; Back as cancel — typing with a remote is dear, and one press of the key habitually used to hide the keyboard
  would erase it; a Back that closes the overlay with the typing kept (as it was) — there was no way to cancel.
  Without the keyboard rejected: the panel in the centre of the whole screen — the field would go down 135 dp and the
  eye loses it; Cancel and Save with the keyboard up — the D-pad at the keyboard does not reach them, and Done
  already is Save; the focus on Cancel — the person did not type in order to cancel. TV20 (Type a link) is the
  overlay over TV18 (the person, 2026-11-19): «Type a link» on TV18 opens it with the title «Config or subscription
  link»; Done — TV21; Back as everywhere: the first hides the keyboard, the second returns to TV18 on the «Type a
  link» row. The screen with one field is gone: one level less, and typing on a TV is one thing everywhere.
- **K34 a file that did not read (TV49):** it used to open TV20 with the paste message. Now the focus returns to the
  Import from file row and the message is its second line in `danger-fg`: «This file could not be read» (a draft for
  the copywriter). The message stands where the D-pad is, at the way that did not work, like a field's message line.
  The next OK on the row, or another way, clears it. Rejected: an F5 warning under the rows — it is yellow, and this is
  an error, and it stands under the list, far from the row in focus; a toast — it goes by itself while the person looks
  for what is wrong.
- **K35 what stays on the TV:** the sections: Interface (Language, App theme, Reduce motion: an F3 toggle row after App theme, K14, TV93; OK
  switches it and Home takes the look at once; Connect button, a value row whose looks open in place with a thumbnail each, Power Comet by default, K43, TV119, TV120; no Home style row: the TV's Home is one), Connection (Connect on launch and
  Start automatically, K51; TLS fingerprint; the app's own traffic, K50; TV158), Routing in Standard (Routing
  mode, Ads and trackers, Split tunneling, DNS server: the ready ones and an own address, Custom), Announcements (K30's switches;
  the section is called so in the app, `settings.announcementsSection`), About (K20's versions without
  copying, then the Telegram group's address written out in `code-s` to read, with no focus, since a TV has no browser to hand it to (TV165, B-0687, approved 2026-12-09), then Collect diagnostics and the licences' row). **No proxy mode on the TV** (the person,
  2026-12-22, #34; K15): the TV has the VPN alone, so no Connection mode and no Proxy row, and Home, the servers' rows and the Exit dialog have
  the VPN's words alone; settings received from another device or restored leave it on the VPN. The Kill switch cannot
  be opened on a TV (a stick has no `ACTION_VPN_SETTINGS`), the rest of it is Advanced. Rejected on the TV: Mode Advanced and all of it (rules,
  Geo files, Ping address, Download updates: all of it is typed), the scale (the TV is fixed, K32), Mimic
  (the phone app's).
- **K35 a plain list, a choice in place (the person's choice, 2026-12-01, B-0593):** Settings stay a full-screen page: the
  sections in the lead under the logo and the navigation, as on Home; the section in main from the top of the safe area as
  a **plain list** of F19 rows (desktop density, 40 or 48 ×1.25), 4 apart (`TV_LIST_GAP`, `TvList`, `TvListRow`), with no
  F19 block and no overline, as Google TV lists its settings; only the row under the D-pad has a fill (hover `surface2`
  and K32's flush ring). ↑↓ along the sections change main at once, → goes into it. A row does one thing: a switch
  toggles in place; a row with its value and › opens what it sets, → as OK — so nothing in a row is walked with ←→: the
  segments of Routing mode and App theme's swatches became rows with values. **A choice opens in
  place** (`TvSettingsChoice`): main shows the section's name in body-s `muted-fg` (where Back and ← return) over the
  setting's title in display, then K16's choice rows (`TvChoices`), the radio marking the one in force, the level opening on
  it; the lead keeps the sections with this one shown (`surface3`), no focus there. OK applies and returns to the row (with
  the tunnel up, the toast below); Back and ← return to the row unchanged; ↑ from the first choice goes nowhere. App
  theme's choices lead with the theme's swatch (K14's colour, 24, radius 4). A level taller than the column runs under its
  foot into a fade and scrolls (TV66). Choices in place: Language (TV24), App theme (TV106), TLS fingerprint (TV66), DNS
  server (TV39; Custom typed in K34's overlay, TV46, TV47), Routing mode (TV107). What is more
  than a choice opens as a screen under Settings (K32's band): split tunnelling (TV60), the licences
  (TV40, TV41), the diagnostics. Back: choice → row → section → navigation. Rejected: Settings as a panel at the right
  over the current screen, a level at a time, on an F12 drawer variant (option 1) — the person: «the drawer looks very
  outdated», option 2 is closer to Google TV; choice screens with a band and a back button (as it was) — a level more and a
  second layout for the same list; ← from a choice straight to the lead — the open choice would vanish from under the
  D-pad with its row; F18 items with `check` for the language and TLS fingerprint — two looks for one kind of choice; F19
  blocks and the «Block» overline in main — a block on black reads as a frame round the rows, which Google TV does not
  draw.
- **K35 TLS fingerprint (the person, 2026-11-23):** a general setting with no choice per provider: a subscription's
  details on the TV do not have it (TV63). The phone's K15 row (`shield_lock`, «TLS fingerprint», the value as the second
  line, ›) after Start automatically (K51). OK opens its choice in place (TV66), as the language's (TV24):
  «From the server» and K15's names under Engine Auto (`tlsFingerprintsFor('auto')`: the TV has no Engine row), K16's
  choice rows, the one in force marked by its radio and in focus on entry; the list runs under the column's foot into a
  fade, and the D-pad scrolls it. A pick applies and returns to the row; Back returns to the row with no change.
  Rejected: K14's select in the row, as on the desktop — an opened panel of eleven items on a remote is the same sheet
  with no place of its own; segments — eleven names do not stand in a row.
- **K35 diagnostics, Logs, Inspector:** About › Support › Collect diagnostics runs the K26–K28 wizard as
  three TV screens under «Settings», with the step indicator: step 1 (TV37) — the providers as K10 choice
  rows and Check addresses in main, Run under them, where the D-pad ends; OK on a provider sets the radio
  and moves focus to Run; OK on a check address opens K34's typing overlay (TV45, TV48), and the TV's address rows have no remove button. Step 2 (TV38) — the run across the screen's width, Stop at the right of the band,
  in focus; the back button and Back also stop it and lead to the result. The result (TV28) has, instead of
  Save and Share, one F1 primary «Send» at the right of the band, which opens the K34 link — the screen
  «Send to another device» (TV29). Back or «Settings» with an unsent result — F13 «Discard the report?».
  Info: the Logs and Routing Inspector rows in the lead under the navigation, where Settings has its
  sections, with the glyphs of Info on the phone and the desktop (`INFO_TABS`: `clarify`, `category_search`): one role, one glyph; `route` is the glyph of the Routing section in Settings' lead; K22's connection card in main. The Logs screen (TV32): «Info» at the left of the band, «Send» at
  the right, K23's level above K23's rows of 32 (code-s ×1.25 = 15 dp: readable, nothing to search with —
  search is not shown on a TV). The table spans the safe area's width, as the band does, and has no Component column: Time 88, Level 56, Message the rest, 467 of the 691 (584 dp, about 64 code-s characters). With Component (136 and its gap 24) the message kept 307, and 39 in the main column alone: a line cannot be read; without it the message would keep 199 in main (249 dp). The component is not lost: it leaves with «Send» (K31). Rejected: the component as a prefix in the message cell (it eats the width of what is read); two lines per entry, as on the phone (5 entries on screen instead of 8); the table in main only, under a heading (199 for the message instead of 467, and an empty space at the left under the back button). Inspector (TV36) the same, K24's outcome tabs in place of the level, an
  Xray-Core session with no Rule column. It records only during a recording the person starts (K24, TV76 to
  TV80): status and Start recording or Stop end the tabs' line, → from the last tab reaches the button, the focus
  stays on it through a start, a stop and a recording that runs out, and it opens there before the first recording,
  when the tabs and Send are off. «Send» opens the K34 link with
  «Hide app names» (K31) over the code.
- **K35 toast with an action** (the person, 2026-11-17): an edit that applies on the next connection — Routing mode and DNS server (as their choice in place returns to the row), Ads and trackers, Split tunneling (on leaving its screen, TV62) — raises, with the tunnel up, K16's toast «Applies on next connection» with «Reconnect» (TV44). On the TV it takes the focus on «Reconnect» at once (the F1 ring) and stays until OK reconnects or Back dismisses it without reconnecting; the arrows do not take focus out of it. After OK and after Back the focus returns to the row that raised the toast. No timer and no × (F8 `remote`): Back on the remote closes it. Place: at the foot of the safe area, on the left edge of the main column, under the section's rows, so the row with the new value stays in view (`TvToastLayer`, `TV_TOAST_BOX`); no scrim: it is not a dialog, the page under it is the same. Rejected: a toast the focus does not reach, as on the desktop (it goes in 5s and «Reconnect» cannot be pressed from a remote: the edit waits for the next connection and the person does not know why); a × as a second D-pad stop (it does what Back does, an extra stop at the only action); a toast at the top, as on the phone (it covers the first rows of main, exactly those that raise it); a toast in the centre with a scrim (it reads as an F13 dialog, and it asks nothing).
- **K35 split tunnelling (B-0469, 2026-11-23; TV60–TV62, TV67, TV68):** OK on the Split tunneling row in Routing
  (TV25) opens a screen under Settings (TV60), not the phone's sheet: a TV has no touch, the D-pad goes a row a press,
  and typing is only through K34's overlay.
- **K35 split tunnelling, two columns:** the lead holds what shapes the list and is in view while it scrolls. At the top
  «Hide system apps», the phone's F3 checkbox, on by default and not remembered. On, it is what can be launched from the
  TV's home (a Leanback entry), the preinstalled among them (YouTube); off, every package (TV61): that is how the
  system's own are reached, for example Chromecast built-in, through which a cast from a phone goes. Under it, 24
  below, the rule type (the person, 2026-11-23): the overline «Rule type» and K16's choice rows in one F19 block —
  «Bypass VPN» and «Through VPN», as Standard's lists are named on the phone (`routing.list`), not Advanced's direct /
  proxy. The type is the list the ticked apps join: a row is ticked when the app is in the chosen list; an app of the
  other list is K18's row «Moves from Through VPN» (or «Moves from Bypass VPN»), and ticking it moves it.
- **K35 split tunnelling, the D-pad and the rule type:** ↑↓ walk the rows and change nothing: the ring stands on
  «Through VPN», the radio and the list stay with «Bypass VPN» (TV67). OK picks: the radio moves, the list is read again
  — the same rows in the same order, the ticks and the «Moves from …» lines change (TV68); the focus stays on the pressed
  row. → from the lead goes to the first row of the list; ← from the list to the lead row the D-pad left (the first
  time, the type in force). The screen opens on the list the routing mode makes the useful one — in All through VPN
  Bypass VPN, in Selected only Through VPN — and does not remember a pick. Rejected: K14's or K16's segments — the
  arrows along segments change the choice, and → towards the list would pass through the second segment and switch it
  on the way; a row with a value and ›, opening a choice as TLS fingerprint does — an extra step for two
  values that are better seen beside the list they set; always Bypass VPN on opening, as on the phone — in Selected
  only the useful list is Through VPN, and it would have to be chosen every time.
- **K35 split tunnelling, the list:** main has K18's rows (icon 32, name, package, checkbox) in one F19 block under the
  overline «Choose apps» (`routing.chooseApps`, as on the phone); the row under the D-pad has the hover fill and the
  ring outside; OK ticks or unticks, the row stays where it is. The order is by name, and the ticked do not rise (the
  person, 2026-11-23): the row does not leave after an OK or after a change of type.
- **K35 split tunnelling, the toast:** K16's toast «Applies on next connection» with «Reconnect», with the tunnel up,
  is raised once — when the screen is left for Routing after an edit (TV62), the focus on «Reconnect», afterwards on the
  Split tunneling row. Not on every tick or change of type: a toast on a TV takes the focus, and every tick would cost a Back.
  Rejected: the phone's sheet as it is — a search field that cannot be typed into from a remote without the overlay, and
  a sheet by touch; a search — a TV has few launchable apps (the person, 2026-11-23); the ticked first — the person: the
  list goes by name; a re-sort right after OK — the row would leave from under the ring; «Hide
  system apps» as a switch — it is a filter of the view, not a setting, as on the phone.
- **Flow T steps** (`tvSteps`): 1 shell and focus (K32); 2 Home, TV1–TV7 (K33): focus starts on the mascot (the `strong-muted` ring in the visor's shape in a `bg` band, and F4's hover: the frame cycles, the label glitches once as the focus arrives, TV1); in Reduce motion, TV114–TV118 (K40), the still mascot at rest and in four states, and with Power Comet TV87–TV92, the button at rest and in four states;
  with no servers one button «Add configuration»; 3 provider and server on Home, TV8–TV17, TV34, TV35, TV50–TV59,
  TV63–TV65 (K33):
  a tile under the D-pad opens its servers at once; ↓ into the list folds the shelf into the strip of names
  above the head (the open one `surface3`), ↑ or Back unfold it; the navigation in the lead stands; each
  frame says where it is entered from and where Back and ↑ lead — these are states of Home, not screens.
  In a server's row two icon-btns: ★ favourite and the ping of this server. Hundreds of servers go by the countries
  column (flag and name). Favourites is a tile; the favourites have an Auto, as a provider does, over their servers
  (TV14). Ping all and Update are labelled, an error is a line under the head, an empty provider is the empty state.
  Ten subscriptions and more are one shelf: the row moves under the focus, cut tiles at the sides and the thumb
  under the shelf say there is more. A long name under the D-pad runs after a second, to its end and back, while
  the focus stands (TV59, K32). Options and delete (TV50–TV58): a long OK on an own server or on a provider's tile
  (and the Menu key) opens the F18 menu at it, there is no visible ⋮; a provider's has Details and Delete; Delete is
  an F13 with the focus on Cancel; afterwards no toast, and the focus at once on what took the deleted one's place.
  Details is the subscription's details as a screen under Home with the provider's name as its title (TV63–TV65):
  in the lead the masked address and the number of servers, in main first what acts (Update, Interval), then the
  routing profile and the DNS — each block one D-pad stop for reading, the column scrolls under it;
  4 link with a device, TV18–TV22, TV49, TV29, TV30, TV33, TV69–TV72 (K34): one link in both directions: the TV
  shows a QR and under it «Scan with your phone's camera» and the address and a code of 6 characters for the
  device that types them; the typing device's step is a line at the left («In Glitch on the other device,
  choose Send to TV and enter the address and code», when sending «…Receive from TV…»). The QR carries a `glitch://link/…` link with the direction, the address, the port
  and the same code, one handshake (CPace). The TV listens in the LAN for 2 minutes, one connection at a time. A config comes here (Receive from phone
  or computer, then K7 step 2.2); a diagnostics report, the logs and the connections go from here. More ways to add:
  a file (one that did not read is the message as a second line of Import from file, TV49) and typing a link in
  K34's overlay over TV18 (TV20). The link screens have no Cancel of their own: its place is the back button in the band.
  With no network on the TV a card of the dead code with its own glyph and words stands in the QR's place, «New code»
  in focus (TV69, TV70); while a phone or a computer that proved the code is served, a card «Receiving from <name>» or
  «Sending to <name>» with a loader stands there instead of the countdown (TV71, TV72).
  5 Settings, diagnostics and Info, TV23–TV28, TV93, TV119, TV120, TV31, TV32, TV36–TV39, TV44–TV48, TV60–TV62, TV66–TV68, TV106, TV107 (K35): a
  full-screen page, the sections in the lead, a section in main as a plain list (Interface, Connection with the start-up switches and TLS
  fingerprint, Routing in Standard, Announcements, About with Collect diagnostics). A row with its value and › opens its
  choice in place, in main under the section's name and the title, the lead keeping the sections (the language, the theme,
  Routing mode; TLS fingerprint, a general setting with no choice per provider, TV66; DNS server, and
  Custom with an own address). A text field is typed in K34's overlay:
  the screen goes dim, the panel with the field and its label stands on the system keyboard and grows upward; Done
  writes; the first Back hides the keyboard — under the field Cancel and Save, the focus on Save; the second Back or
  Cancel close without a write; the focus is on the field's row (TV45 a check address, TV48 the keyboard hidden,
  TV46 an empty Custom, TV47 an address that does not read). Diagnostics is three screens: the provider and Run, the
  run with Stop, the result with «Send» (the screen «Send to another device»); Info is K22's card and the Logs and
  Routing Inspector rows, with «Send» on Logs and Inspector. Split tunneling (TV60–TV62, TV67, TV68) is a screen under Settings: in
  the lead «Hide system apps» and the rule type — «Bypass VPN» or «Through VPN», as Standard's lists (↑↓ along it
  change nothing, OK picks); in main the apps by name, the ticked do not rise; OK ticks, the row stays; there is no
  search. A change that applies on the
  next connection (Routing mode, Ads and trackers, DNS server, Split tunneling — the toast is raised once, on leaving the
  screen) raises, with the tunnel up, K16's toast «Applies on next connection» with «Reconnect» (TV44): the focus
  at once on «Reconnect», the toast stands until OK reconnects or Back closes it; afterwards the focus is on the row
  that raised it.
