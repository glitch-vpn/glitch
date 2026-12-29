# The tablet (K36; flow B)

Part of the `glitch-design-system` skill; read `../SKILL.md` first. The pages win over this digest.

**Flow B — the tablet.** Card K36 in `design/cross-platform/cards/K36-tablet.jsx`, its stage and pages in
`K36-tablet-stage.jsx` and `K36-tablet-pages.jsx`; frames `TB1`–`TB17` and `TB20`–`TB25` in `screens/B-tablet-layout.jsx`, flow N's
`TB18`, `TB19` in `screens/N-tablet-settings.jsx`; the step rules and frame labels are `design/cross-platform/flows/flow-B.js`. The tablet
(B-0477, the code B-0478): landscape — from 840 wide and 480 high — takes the TV Home's grid (K32, K33) at a
finger's density: the phone's tokens, targets 48, no focus rings, a tap instead of focus, a swipe along the
shelf. Portrait is the phone's shell. Every frame's label says what a finger does on it. The choices and the
rejected options are in K36's rules. K36 and its frames TB1–TB17, TB24 and TB25 are approved (2026-12-01, B-0477); TB20–TB23 are approved
2026-11-30 (B-0579).

| row | size | frames |
|---|---|---|
| Home, landscape | 1280 × 800 | TB1–TB10 |
| Home, refused update (proposal #1348) — K11's reply follows the warning on its last line above search. The chevron stays even if no words fit. Tap the warning for the full reply in a drawer. | 1280 × 800 | TB58 |
| Home, search (#69, approved 2026-12-23): under the head, inside the provider or across every server on Auto; over the keyboard the shelf and the head give way | 1280 × 800 | TB42, TB43 |
| Settings, Info and containers | 1280 × 800 | TB11–TB15, TB24 |
| portrait | 800 × 1280 | TB16 |
| small landscape | 960 × 600 | TB17, TB25 |
| Home in Reduce motion, the still mascot | 1280 × 800 | TB26–TB29 |
| Home with Power Comet and Reduce motion | 1280 × 800 | TB20–TB23 |
| Home, the link lost | 1280 × 800 | TB30–TB33 |
| Edit config (B-0691, approved 2026-12-09) | 1280 × 800 | TB34, TB35 |
| About, the Telegram group (B-0687, approved 2026-12-09) | 1280 × 800 | TB36 (flow N) |

- **K36 when the layout applies:** the window from 840 wide and 480 high (the window classes «expanded» and
  «medium»); otherwise the phone's shell. The window decides, not the device: a tablet in portrait (800), a
  split screen and a phone on its side (840 × 390: the shelf, the head and at least three rows do not fit by
  height) get the phone's; an unfolded foldable gets the tablet's. A change of width (rotation, a split
  screen) changes the layout on the fly: the open tile and the choice stay (B-0478). The frame is
  1280 × 800 dp (the Medium_Tablet emulator: 2560 × 1600 at xhdpi). The system's bars — the status bar 24 at
  the top and the gesture bar 24 at the bottom — are drawn over the app's `bg`, edge to edge. Inside them the
  insets are 24 at the sides (as the desktop's page: the screen is wide) and 16 above and below. The TV's
  grid: the band 56, under it the lead 320 and main 888, 24 between them. Under 1024 wide the lead is 240
  with the mascot at D 168 (the extension's) and the countries column is 160 (TB17). Portrait is the
  phone's shell unchanged, only a column: the content in one column of at most 500, centred (the width of
  the F6 sheet, so a sheet rising over it lines up with it); the header and the navigation full width
  (TB16). Rejected: stretching the phone to 800 (a toggler 700 from its label, the server button 768); the
  landscape layout in portrait (at 800 the lead and main leave the list under 300).
- **K36 touch density:** the phone's tokens, not TV ×1.25 and not the desktop's: controls 40, icon-btn 32
  with a 48 hit area, list rows 48 and 56 with two lines, 8 between rows. Home's parts are the K33 files' (`cards/K33-tv-home*.jsx`) with
  `density` = `touch` (`TvDensity`): the same code, other sizes and states. The target is 48 everywhere:
  where the visible is smaller (icon-btn 32, a country 48 on a 56 step) the neighbours' areas meet and do not
  overlap. There are no focus rings: a touch holds no focus. Where the TV has focus the tablet has a tap: a
  tile opens its servers, a row selects the server, a country scrolls the list. Hover (mouse, stylus) and
  pressed are the kit's rows: `surface2` and `surface3`; a selected row and the open tile are `surface3` and
  do not change under a finger. With a (Bluetooth) keyboard the F1 ring comes back as on the desktop: 2, not
  3. Rejected: TV ×1.25 density (from arm's length a 70 row and a 17.5 body are excessive, half as many
  servers fit); the desktop's density (rows 40 and icon-btn 28 are under 48 for a finger).
- **K36 Home in Reduce motion (TB26–TB29; K40, B-0618; approved 2026-12-02, q66):** the still wordmark in the band and the still mascot (F4 `still`) at D 217,
  K9's status under it as under the running mascot, in four states: TB26 idle (a tap connects), TB27 connecting (four loader bars at full height; a tap is
  blocked), TB28 connected (the dog on one frame of its glitch; a tap disconnects), TB29 error (RETRY; a tap retries). With Power Comet (K43's Connect button
  setting; K40, B-0579; approved by the person 2026-11-30, q32; the button redrawn flat at his note the same day, B-0599) the large power button (160)
  stands where the mascot is, its status 24 under its box: TB20–TB23 in the same four states. The rules are in `areas/shell.md`, K40.
- **K36 Home (TB1–TB10):** one page, as on the TV: the hero at the left (the mascot at D 217, under it K9's
  status, the server's name, the provider with `vpn_lock` if Auto chose, the traffic), at the right the shelf
  of tiles, the open tile's head and its servers with the countries column. Nothing scrolls away: the shelf
  and the head stand, and the list and the countries column scroll each on its own — a finger reaches the
  shelf from anywhere, so there is no reason to hide it (on the TV it went away to give height to the list
  under the D-pad). At 800 high the list holds about six rows. The shelf is swiped. The tile is 152 × 72
  (140 on the TV): in the 888 column five tiles whole and the sixth cut about half into the fade at the
  screen's edge — that is what says there is more. The thumb under the shelf shows only while the row moves
  under a finger, like the system scrollbar (TB8); at rest there is none. There is no «+» tile: Add and QR
  stand in the band, as in the phone's header, and at the end of a shelf of ten subscriptions the «+» would
  be four screens of swipe away. The order as on the TV: Auto, Favourites, the providers by last use. The
  provider's options (Account, Support, Details, Delete — K10's F18 menu) are the ⋮ in the head after Update
  and Ping all, and the same menu on a long press on a tile. While Ping all runs (TB7, K8 «Ping all runs», #725) its button reads «Stop» with the ring gauge of the share measured in the icon's slot, named «Stop ping, 1,800 of 4,241», at Ping all's width so Update and ⋮ do not move; a tap ends the run, a loader stands in the ping slot of the servers not measured yet, and the order holds. The Auto tile (TB5) is its one row with Update all and Ping all to its right and nothing under it (#735). Pulling down updates the open
  subscription alone, or all subscriptions on Auto (K42): the indicator's circle over the list, under the head. The empty
  Home (K3): the mascot at 60 % and not pressable, the empty state with «Add configuration» in main, no shelf
  (TB9).
- **K36 server row, favourite and ping:** the row is K11's row, 56: the flag, the name over K8's protocol (or
  over «Connected» — in a proxy mode «Proxy» (TB38) — with a green dot at the tunnel's node), the ping and two F1 ghost icon-btns 32, 16
  apart — ★ favourite and `pulse` ping of this server (B-0471, B-0472). They show on every row: a finger has
  no focus that would reveal them, as on the TV. The ★ of a non-favourite is the outline `star_outline`, a
  favourite's the filled `star` (K33). At rest the outline and the pulse are `muted-fg`, a favourite's filled
  ★ `fg`: the column of buttons stays quiet beside the names. A tap on the row selects the server (with the
  tunnel up it reconnects), a tap on ★ goes into favourites and back at once, no toast; a tap on the pulse —
  a loader in the button, the number comes into the ping slot. A long press on a row opens an F18 menu under
  it, right-aligned over the buttons: the same in words («Add to favourites» or «Remove from favourites»,
  «Check ping»), and for a server of the user's own also Rename, Edit config, Share, Send to TV and Delete (K11; TB34, seven items fit only above the last row; Edit config opens K7's editor filled with the server's config in the touch drawer, TB35, flow S step 28). The menu is the way for
  TalkBack and for those who do not recognise the glyphs; the buttons the quick way. The strings are drafts
  for the copywriter. Rejected: buttons only on the selected row (to mark a server it would have to be
  selected, and selecting reconnects); a long press only (the favourite hidden, while the person asked for
  it to be easy, B-0469, 8); the ping number as a button (not to be found); ⋮ on every row (a third glyph
  where two are enough).
- **K36 navigation:** chosen: the F5 pill at the top of the main column, in the band together with Add, QR
  and the bell at the right; the logo centred over the lead, on the mascot's axis, as on the TV. The active
  item is named by its word, the band does not leave — reachable always. The pill under the logo as on the
  TV (K32) is not taken here: on the TV it went into the lead for an extra server row at rest; on the tablet
  the band holds Add, QR and the bell too and they have nowhere else to stand at the top: the shelf runs to
  the screen's edge, the head is taken by Update, Ping all and ⋮, and on Android the bell and Add stand at
  the top right. A band over main would stay for three glyphs and the list would gain no row; and the list
  here does not go away and holds about six rows at 800. The TV's grid is the same (lead and main, B-0478
  builds it from one code), the pill's place is a layout parameter. Rejected: the phone's bottom pill (it
  hangs over the last rows of the list and the end of the countries column, and in landscape the bottom of
  the centre is between the palms, farthest from the big thumbs); the desktop's rail sized for touch (56,
  items 40 with a 48 area): glyphs without words (no hover hint on touch), a fourth column at the left before
  the hero and 80 less width for the list, and its own active-item language (`surface2` and a green glyph)
  beside the blue pill of the TV and the phone.
- **K36 Settings and Info (TB11–TB14, TB24, TB25):** Settings is a list and its detail, like Android's tablet
  settings: the phone's sections as rows of 48 in the lead (Interface, Connection, Routing, Announcements,
  About — the TV's order, one for both shells, the person 2026-12-01; `TvSectionList` at touch density), the section in main as the phone's F19 blocks in a 640 column
  at the start of main, as a desktop tab: the toggler stands near its label. There is no section title over
  the blocks — it is chosen in the lead. Routing, a screen of its own on the phone, is a section here: a list
  with its detail has no level to push. Info: K22's connection card in the lead, in the hero's place; in
  main K13's tabs Logs and Routing Inspector and at the right of their line the stream's actions (pause,
  Clear, Share — 32, 16 apart, as in the phone's screen header), under them the toolbar on one line (the
  level and the search; for Inspector the outcome tabs and the search), under it the phone's two-line rows
  (K23, K24) across the width. A record opens K25's details in the drawer. A choice in settings (Language,
  Mode, Engine, DNS…) opens in a drawer, not a sheet (TB13).
- **K36 Routing Inspector (TB24, TB25):** the recording — K24's status («4:12 left» while it runs, «1,284 routes» after it, empty
  before the first), 12, then Start recording or Stop as an F1 secondary compact 32 — stands on the tabs' line where Logs' pause stands, before
  Clear and Share (icon-btns 32, 16 apart). Under the line the toolbar is one line, as Logs': the outcome tabs, 4 × 72, in the
  level's place, then the search. That is the desktop's and the phone's rule — the recording takes the pause's place, Clear and Share stand where they
  do in Logs — and both tabs stay one shape: the tabs' line ends in the stream's actions, the toolbar is filter and search. Before the
  first recording the outcome tabs, the search, Clear and Share are disabled (0.4), as in K24.
  Checked at the narrowest width: main is 648 (960 × 600, TB17); in Russian, in the longest pair — «1 284 маршрута» and
  «Начать запись» after «Логи | Инспектор маршрутов» — about 16 is left between the tabs and the status beyond the gaps; in German
  («Aufzeichnung starten») about 30; while recording («Осталось 4:12», «Остановить») the line is shorter (TB25).
  If the line still does not fit (a large system font) the tabs Logs and Routing Inspector lose their words and stay 32 icons with
  the name in aria-label (K13's rule); the recording keeps its words. Rejected: the recording in the toolbar after the search, as on the desktop
  — in 648 the outcome tabs 288 and the recording about 240 leave the search about 90 against F2's minimum 248, and the toolbar would have to wrap;
  a line of its own for the recording, as on the phone — 44 of height from the list (smaller at 600) for two elements on a wide screen; the status in the lead under K22's card — the
  status and the button that changes it would stand in different columns.
- **K36 Home with Play in portrait (LB1, flow L, K42):** approved 2026-12-01 — see `areas/servers.md`, *Home with Play*. The portrait screen draws the page
  across its width in the 24 insets, the countries as a 200 column beside the servers, with the phone's band (`TabletPortraitBand`: logo, then Add, QR and the bell) and K42's bottom bar across the width.
- **K36 containers:** chosen: in landscape every F6 sheet is an F12 drawer at the right, 536, from the
  status bar to the bottom of the screen, in the mobile scope of the tokens (`RightDrawer` `touch`):
  controls 40, ← and × 32 with a 48 area, rows 48. That is adding a config (K7, TB15), a choice in
  settings, the details of a subscription and of a record, Share, the Add rule wizard, the diagnostics
  (K26–K28) — one rule, as on the desktop. Closing: ×, a tap on the scrim, the system's Back from the first step; on a later
  step Back returns to the one before, as ← does (#1287); «Stop adding?»
  after useful work as everywhere (F13). Why: a 500 sheet in the middle of a landscape screen is the
  phone's panel floating in the centre, its handle and the swipe down far from both hands; with the
  keyboard up (≈ 320 of 800) the sheet is left ≈ 430 and the field fights the keyboard — the B-0476 trap.
  The drawer starts at the top, so the title, the field and Paste stand above the keyboard (TB15). Material 3
  for expanded also puts a side panel in place of a bottom one. As it is: the notification centre K30 is
  already a right drawer on every shell (touch scope, like the rest); the dialog F13 is 358 at the screen's
  centre, as on the phone; the F8 toast is the phone's, 358, 16 below the status bar, at the screen's
  centre. In portrait everything is the phone's: F6 sheets up to 500, centred.
