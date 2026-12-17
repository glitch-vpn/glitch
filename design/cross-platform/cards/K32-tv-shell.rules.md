# K32 · Android TV, the shell and the focus language — the rules under the card
Status: approved 2026-12-03 B-0610

## Scale and grid

- TV has no pointer and no touch, so the stage is the desktop scope of the tokens (--control 32, list row 48,
  F19 row 40) × 1.25 (TV_SCALE): body 14 reads as 17.5 dp, a 48 row as 60 dp. No new size: the cards'
  components sit on screen as they are. Canvas 960 × 540 dp; safe area 48 dp on the sides and 27 dp top and
  bottom — all content inside; past the edge only the scrim and a clipped shelf tile running to the screen
  edge, like a streaming row (K33).
- Every page stands on one grid: lead 244 on the left, main on the right, 24 between. In lead, the logo and
  under it the navigation, both centred on the column — on the mascot's axis; under them, what the page
  owns: the mascot on Home, sections in Settings, the Logs and Routing Inspector rows in Info. Main starts
  at the top of the safe area: the shelf, a section's rows, the connection card. Navigation is in one place
  on every page; ← from main always lands in lead.
- Not drawn, and code settles it: Flutter on TV takes the system's devicePixelRatio (2.0 at 1080p, 1.33 on
  the stick); TV_SCALE is a logical scale on top.

## Focus

- One focus, always, and it never vanishes: after any action it sits on a live element of that screen (a
  closed screen — on the element that opened it). The ring is F1's (token focus, strong-muted in every theme)
  at --focus-width = 2, so 2.5 dp, flush outside the edge (offset 0): between the ring and the text, the row's
  or tile's own padding, 12. A focused row or tile also lifts its fill one step (surface2) — focus reads twice,
  thin ring included (the person's decision, 2026-12-01, B-0592, option B).
- Only a shelf tile grows (K33): at focus 1.04, 172 × 72 becomes 179 × 75, over the gap — neighbours stay,
  the row does not reflow. Scale comes and goes in 200 ms on the shared curve (cubic-bezier(.32,.72,0,1)) with
  the ring; under Reduce motion (K40) and with system animations off (duration scale 0) there is no scale —
  ring and fill snap. Rows, buttons, segments, navigation and the power button do not grow: a row is wide (up
  to 423 in main), 1.04 would add 8.5 each side, and rows of unequal width would move by different amounts.
- The ring is never clipped: every scroller insets by 6 (FOCUS_ROOM), which holds the ring of 2 and the tile's
  growth — 3.4 at the side and 1.4 top and bottom, 5.4 of the 6. The first tile at main's left edge (TV104)
  runs 5.4 into the gutter of 24 toward lead; the last, the Add tile, sits at main's right edge (TV105): the
  row's clip runs on to the screen edge, past the safe area. Logs and the Inspector keep their layout (the
  person, 2026-11-30): their rows do not grow, only the ring changes, as everywhere.
- The ring is strong-muted, neutral, not accent-blue-fg (settled with the person after a review on the stick,
  16.11.2026): with the VPN off a blue ring sat on the visor's blue frame (brand-blue) and focus did not read —
  the first thing seen on opening the TV app. A neutral ring stands clear of all four visor frames, of the
  active nav item's blue fill, of a filled segment and of primary, in the dark theme and the light ones.
  strong-muted, not fg — the person's decision (17.11.2026): the ring is a step lighter than a row's and a
  tile's text and does not argue with it, and on a focused row's surface2 and an open tile's surface3 it is
  at least 8:1 in every theme; in the dark theme it already reads white, as on Google TV; the visor holds it
  with a bg halo (below). Rejected: a blue ring with a bg backing in the gap (the ring shows, but blue on blue
  stays one blot from three metres); a ring in the current frame's colour (each state its own focus, and green
  and pink already mean connected and an error).
- Mascot: the ring follows the visor (F4 focus), not a box round the dog; the visor is the button. A remote
  has no hover, so the mascot's focus on TV takes F4's hover with the ring: the frame shifts brand-blue →
  gold → pink → green over 3s while focus stays on the mascot, and the label gives a glitch shadow of 0.3s as
  focus arrives. That shift is the only focus motion on Home at rest, so the eye finds focus at once, even when
  the ring is small for the room. Rejected: the label glitching on a loop (a twitching word on a screen watched
  for a long time). On the tablet (K36) there is no focus; a keyboard has only the ring.
- The visor's ring is the same thickness 2 as the rest of TV, and stands in a bg halo (F4): the gap of 3
  between frame and ring, and a band of 2 outside, are painted bg over the dog, the ring in two tones, as
  Windows draws focus. The halo is its gap, so the ring does not lie flush on the frame. On the connected dog
  of the dark theme the live art is fg and the ring is strong-muted, a step apart (1.5:1), and without the halo
  a light ring merges with the art's light bands: on the stick, focus there showed only as the frame's shift
  (17.11.2026). The art stays fg and does not run under the ring (F4): it is the connected sign on every
  screen, not only under focus. The halo is the same in every state and theme, and on the desktop with a
  keyboard. Rejected (in full in F4): masking the art under the ring — the live layer would have to know about
  focus; a halo only outside — white bands remain in the inner gap; a halo only on the connected dog in the
  dark theme — two looks for one ring; a visor ring thicker than the rest, 3, as it was — two thicknesses for
  one focus, and light on light merges at any thickness. The halo is only the mascot's: F1's ring on rows,
  tiles and buttons stands on the container's surface, not on fg art.
- Reduce motion's power button (K40): ring 2, but 2 clear of the round contour (--focus-offset-round), as the
  visor in its halo: flush, the focus ring lies on the state's coloured contour and reads as a thickening, not
  as focus.
- Navigation: a ring round the item, and a focused item names itself (F5 focus). A button, an icon-btn and a
  segment: F1's ring flush. Lists keep 8 between rows. Rejected: a ring on the inside edge of a row — it
  presses against the text.

## The focus choice (B-0592, 2026-12-01)

- The person (2026-11-30, Google TV on a 55"): Google TV's elements rest with no stroke, and in focus grow a
  little and take a white stroke flush to the edge; our ring stood 2 off the element at thickness 3 (3.75 dp)
  and read heavier. Compared on a tile, a row, a button and the power button, three axes: gap (2 or 0),
  thickness (3 or 2) and scale (none, tile only, everything). The person chose B (2026-12-01, q39): flush, 2,
  only the tile grows, 1.04; the power button keeps a gap of 2. Clipping at a column's edge at ×1.06 and ×1.1
  (on the card) must not happen in the app — hence TV104 and TV105, focus on the first and last tile at the
  column's edges, the ring whole.
- Rejected: A, as it was — ring 3 at 2 from the edge, no scale: the gap on a surface2 fill read as a second
  contour, and 3.75 dp is heavier than Google TV's 3 dp stroke.
- Rejected: C, flush, 3, everything in focus grows to 1.04 — a full-column row leaves the clip of 6 at both
  ends (8.5 and a ring of 3 at the side), a button in a row overlaps its neighbour, a ring of 3 flush on the
  power button merges with the contour; every element growing along a D-pad path is constant motion on a
  screen watched for a long time.
- Rejected: D, flush, 2, no scale — calmer, but the main difference from Google TV that the person noticed, a
  card growing in focus, does not appear; a ring flush on the power button — as in C.
- Rejected: scale 1.06 — 5.2 plus a ring of 2 is 7.2, which does not fit the clip of 6 at main's edge, so the
  first tile's ring is clipped on the left (FOCUS_ROOM would have to be 8 in every scroller), 4.8 to the
  neighbour. Scale 1.1, as a Material card for TV — 8.6 plus a ring of 2 is 10.6: the ring is clipped, 1.4 to
  the neighbour, tiles nearly touch; Google TV's cards are larger and its gaps wider.
- Rejected: a fill instead of a ring, as Google TV's settings rows (a light plate, dark text) — ping, protocol
  and flag colours lose contrast on a light plate, and a focused row would stop being the same row; a white
  ring (fg) instead of focus — settled with the person on 2026-11-17; a 1.05 grow on everything in focus, as
  in Leanback — rows of unequal width move by different amounts.

## Navigation

- Chosen: an F5 pill in the lead column, centred under the logo and above the mascot — logo, navigation and
  mascot on one axis. Main gives the navigation nothing: the shelf starts at the top, and on Home at rest
  (TV1, TV4, TV8) Auto and two servers show whole under the head — it was Auto and one, the second clipped.
  The navigation does not scroll away with the list: it is in the other column.
- In lead the pill names one item (F5 labelFollowsFocus): at rest, the active one; while the D-pad is in the
  pill, the one that holds focus, with the ring, and the active one keeps the blue fill and the glyph. So the
  pill is no wider than one label: 164 plus the label, the longest «Настройки», about 230; lead 244 (was 200),
  main about 423. Two labels at once («Главная» and «Настройки») would be about 280.
- The pill sits under the visor: F5 compact — 40 (50 dp), padding 4, item 32, glyph 20, label label-s (15 dp);
  the mascot's visor at D 140 is 59 (74 dp). Navigation must not outweigh the main action, and a pill of 56
  stood taller than the visor. The height it gave back went to the mascot: D 140 (was 128). Rejected: a pill
  of 44 with padding 6 — the item's ring still lands on its edge, and it is taller; an item of 28 with a glyph
  of 16 — small from three metres.
- D-pad: from the mascot ↑ to the pill (the active item), ↓ from the pill to the mascot; ←→ along the items;
  → from the last item to the shelf (the open tile); ↑ from the shelf to the pill, as ↑ from the shelf used to
  reach the navigation above it; ← from the first tile to the mascot. On Settings and Info, ↑ from the first
  section or lead row and from the first main row goes to the pill. OK or ↓ enters the page.
- Rejected: (a) a smaller pill in the old place above main — item 40 and padding 8 are part of F5, the tightest
  pill of 40 frees 16, and a server row needs 56 (48 and 8 between rows): an extra row does not fit, and the
  logo still misses the mascot's axis; the pill above main, as it was — 72 of height taken from the list; a
  rail that expands into labels — an extra panel and a scrim for three items; a Leanback side menu — the same;
  three buttons with no labels — from three metres a glyph without a word does not read.

## Leaving a screen

- Chosen: a back button in the screen's band. Pages (Home, Info, Settings) are navigation tabs; everything
  opened from them (ways to add, the link, logs, the Inspector, Split tunneling, the diagnostics
  steps) is a screen, except a setting's choice that opens in place in its section (K35), and its band keeps
  the page's places: where a page has the logo — the back button, F1 secondary with arrow_back and the name of
  the page Back leads to («Info», «Settings», «Home»), at the left edge of lead — no mascot under it, the axis
  the logo and the navigation stand on — and it starts the row, as the content under it does; at the start of main
  — the screen's title in display; at the right — the screen's actions (Send, Stop). Going down a level changes
  what the band says, not where: where you are is the title, the way up is the word on the button. The band
  does not scroll away: nothing else says where you are.
- The remote: a screen opens with focus on its content, not the back button; ↑ from the top of the content
  lands on the back button in the band, → along the actions. OK on it is what the remote's Back does (and asks
  «Stop adding?» or «Discard the report?» the same way). Link screens have no Cancel of their own: its place is
  the back button, and when nothing is left to choose, focus stands on it (TV19, TV29, TV30). The name is the
  page's short name and fits in lead 244, about 20 Cyrillic characters: the copywriter gives a short form
  («Добавление» instead of «Добавить конфигурацию»).
- Rejected: breadcrumbs, focus on each crumb — TV is at most three deep, each crumb is an extra D-pad stop on
  the way to the content, and «Settings › About › Diagnostics» does not fit in German; F5 navigation left on
  screens — it answers which tab, not the way up: on Logs the active item would be Info, leaving would read as
  a tab change, and 56 of height would leave the list; one icon-btn ← with no word — from three metres a glyph
  without a label does not read (the same as the navigation); a «Back» hint at the bottom — it takes no focus
  and names a remote key the person had already failed to find.

## A long band title (B-0583)

- Chosen: a screen title always starts at main's edge — 383 on the 960 × 540 canvas, on the axis of screens
  with a main (Language, DNS, licences) — in the type's display role, 20/28 500 (25 px on TV). Its place is
  from 383 to the actions, minus 30: no actions, 529; with Send, 342 in Russian («Отправить», a button of 157)
  and 375 in German («Senden», 124). Every title the app ships fits one line in all six locales. Measured on
  960 × 540: TV36 «Инспектор маршрутов» 289 of 342, «Routing-Inspektor» 227 of 375, «Yönlendirme denetimi»
  265, «Inspector de rutas» 234; with no actions the longest are «Отправить на другое устройство» 422 of 529
  (back button «Инспектор маршрутов», 262, when sending from the Inspector), «Получить с другого устройства»
  402, «Von anderem Gerät empfangen» 385, «Раздельное туннелирование» 372, «Recibir desde otro dispositivo»
  364.
- On the stick «Инспектор маршрутов» was clipped for another reason: code draws display as Tektur 24/32 600,
  not the type's 20/28 500, and at 30 px and 600 the line is about 357 in a place of 344. Code diverging from
  the type (display, and a Tektur 500 the app's assets lack); tokens-sync fixes it, not a band rule.
- When a title is still longer than its place — a name from data (a provider on TV63, a licence package on
  TV41) or a string that appears later — it wraps to a second line in the same place. Two display lines are
  2 × 28 = 56, the band's height exactly: the band does not grow, what is under it does not shift, the back
  button and the actions stay centred on the band. A word with no spaces breaks at any character. Past the
  second line, an ellipsis. The open tile's head (K33) and the titles of a sheet, a drawer and a dialog do
  the same: two lines, then a cut.
- Rejected: (a) the title right after the back button — it leaves main's edge, breaks from the content under
  it on screens with a main, and its start jumps from screen to screen and language to language after the word
  on the button: the band stops keeping the page's places; the 200 px this frees no string needs. (b) a smaller
  step for a long one (title 16/24) — one role, two sizes, the title's weight depends on the language, and 20
  dp is small from three metres; in the type, one role is one style. (c) an ellipsis on one line, as it was —
  the title answers where you are, and a cut one does not. (d) a marquee — a title never holds focus, and a
  run with no focus is motion on a screen watched for a long time (a run only under the D-pad, A long name).
  (e) squeezing or dropping the actions — F1 does not cut its label, and Send and Stop are the screen's actions.

## Back and the remote

- Back goes up one level, always. On Home one chain: from the list, the country column and the head — to the
  shelf (the strip unfolds, focus on the open tile, the list from the start again, TV8); from the shelf — to
  the mascot; from the mascot — the exit dialog. Navigation is not in this chain: it picks a page, not a level
  of Home; Back from it goes to the mascot. On Settings and Info: from main to the section or row in lead,
  from there to the navigation, from there to Home on the mascot; from a screen — back where it opened, focus
  on what opened it; the back button in the band does the same. From the mascot on Home, Back opens F13 «Exit
  Glitch?»: Cancel (focus by default) and Exit; body «The VPN stays on.» when the tunnel is up, and in Proxy «The
  proxy stays on.» (TV171, #34, approved 2026-12-17). A second Back in a row is Cancel.
- OK is the main action. Play/Pause is Ping all on the open tile; CH+ and CH− (⏩ ⏪) are the next and previous
  country. What a row is asked often sits in it as buttons (★, ping); the rest of what the phone does with its
  server and a provider is a menu a long OK opens on the row or tile, and where the remote has a Menu key, that
  too (K33, Options and delete). No visible ⋮ on TV. The D-pad order is written over every frame.
- While connecting (the person, 2026-12-03, q82, B-0610): OK on Connect stops the attempt, on every look (the
  mascot, Power Comet), as a press on the phone and a click on the desktop; focus on the mascot plays F4's
  hover over the loader, as in every state, with no word in the visor (K9, TV3, TV115; Power Comet — TV88,
  TV126). Back is as always, up one level: from the mascot, the exit dialog (TV127), body «The VPN stays on.»,
  as with the tunnel up: the attempt goes on without the app and will bring the VPN up. The old rule, OK
  blocked and Back cancels connecting, is gone.
- Why Back is not cancel: one key would mean two things on one element, by state; the person pressing Back to
  leave would cancel a connection they did not mean to, and a second Back would open the exit. Cancel is an
  action, its key is OK, as for every action on TV; Back is navigation, up one level, always (above). Also
  rejected, a dialog body about connecting («Connecting continues.»): a new line for a few seconds, and «The
  VPN stays on.» is true — the VPN will come up and stay.

## A long name (the person's review, 2026-11-19)

- A name a row or tile cuts with an ellipsis runs while the D-pad stands on it: 1 s after focus arrives the
  text moves left at Android's marquee speed (TextView, 30 dp/s) to its end, rests 1.5 s, returns to the start
  in 300 ms on the shared curve, waits 1 s and runs again — until focus leaves. Focus leaves — the name snaps
  to the start, with the ellipsis. While it runs there is no ellipsis: the hidden edge fades into the fill
  under it over 12, on the side where text is hidden. A name that fits, and rows not in focus, do not move:
  they keep the ellipsis (TV59).
- Where: a server name in a row, the server name under the mascot on Home (while the D-pad is on the mascot),
  a tile name on the shelf, the open tile's head. The head writes the name on two lines and cuts only past the
  second; then its second line runs — the rest of the name as one line — while the D-pad is on the pool's
  buttons to the right of Auto (Update, Ping all), and the first line stays. One name runs — the one under the
  D-pad: a focused tile runs, the head under it stays; while the D-pad is on the mascot, the name under it
  runs, and names on the shelf and in the list stay. The name strip (TvShelfStrip) does not run: it has no
  focus. System animations off (Remove animations, duration scale 0) — nothing runs: an ellipsis, as at rest.
- Rejected: running the moment focus arrives — the D-pad passes rows, and each would twitch on the way; a run
  both ways at the same speed — text moving back does not read, and the motion doubles; a looped run with a
  gap, as TextView does — start and end of the name on screen at once, so the name reads as two; a return by a
  jump — the eye loses the start; wrapping the name onto a second line in focus — the row grows and shifts the
  list under the D-pad; every cut name in view running — a screen of marquees.
