# K36 · Tablet — the rules under the card
Status: approved 2026-12-01 B-0477

## When the tablet layout

- Width from 840 and height from 480 dp — window classes «expanded» and «medium»; otherwise the phone shell. The
  window decides, not the device: a tablet in portrait (800), a split screen, a phone on its side (840 × 390 —
  the height cannot hold the shelf, the head and at least three rows) get the phone; an open foldable gets the
  tablet. A change of width (rotation, a split) changes the layout live: the open tile and the selection stay
  (B-0478).
- The frame is 1280 × 800 dp (Medium_Tablet: 2560 × 1600 at xhdpi). The system bars — a status bar of 24 on top
  and a gesture bar of 24 at the bottom — draw over the app's bg, edge to edge. Inside them, insets of 24 on the
  sides (as on a desktop page: the screen is wide) and 16 above and below. The TV grid: a band of 56, then lead
  320 and main 888, 24 between them. Under 1024 of width the lead is 240, the mascot D 168, the country column
  160 (TB17).
- Portrait is the phone shell unchanged, only the column: the content in one column up to 500, centred (an F6
  sheet's width, so the sheet sits right over it), the header and the navigation full width (TB16). Rejected:
  stretching the phone to 800 — the toggle sits 700 from its label, the server button at 768; the landscape
  layout in portrait — at 800, lead and main leave the list under 300.

## Touch density

- The phone's tokens, not TV ×1.25 and not the desktop: controls 40, an icon-btn 32 with a target of 48, list
  rows 48 and 56 on two lines, 8 between rows. Home's parts come from kit-tv.jsx at density = touch (TvDensity):
  the same code, other sizes and states. The touch target is 48 everywhere: where the visible part is smaller
  (an icon-btn 32, a country of 48 on a step of 56) the neighbours' targets meet and do not overlap.
- No focus ring: a touch does not hold focus. Where TV has focus, the tablet has a tap: a tile opens its
  servers, a row chooses the server, a country scrolls the list. Hover (a mouse, a stylus) and pressed are as
  on the kit's rows: surface2 and surface3; the chosen row and the open tile are surface3 and do not change
  under the finger. With a keyboard (Bluetooth) the F1 ring comes back as on the desktop — 2, not 3.
- Rejected: TV density ×1.25 — at arm's length a row of 70 and body 17.5 are more than is needed, and half the
  servers fit; desktop density — rows of 40 and an icon-btn of 28 are under 48 for a finger.

## Home (TB1–TB10)

- One page, as on TV: the hero on the left (mascot D 217, under it the K9 status, the server's name, the
  provider with vpn_lock when Auto is chosen, the traffic), on the right the shelf of tiles, the open tile's
  head and its servers, with the country column. Nothing slides away: the shelf and the head stay, and the list
  and the country column each scroll on their own — a finger reaches the shelf from anywhere, so nothing is
  gained by hiding it (on TV it slid off to give the list height under the D-pad). At a height of 800 the list
  holds about six rows.
- The shelf scrolls on a swipe. A tile is 152 × 72 (172 on TV), with the TV's insets, 12 and 8 (K33, Near a subscription's end; approved 2026-12-27 #1237): in a column of 888 five tiles sit whole and a
  sixth is cut about in half, into the fade at the screen's edge — that is what says there are more. The
  scroller under the shelf shows only while the row moves under the finger, like the system scrollbar (TB8);
  at rest there is none. No «+» tile: Add and QR stand in the band, as in the phone's header, and at the end
  of a shelf of ten subscriptions a «+» would be four swipes in. The order is the TV's: Auto, Favourites,
  providers by last use. K10 decides which groups appear. A tile that disappears leaves Auto open.
- A provider's options (Account, Support, Details, Send to TV, Delete — the F18 menu, K10) are the ⋮ in the
  head, after Update and Ping all, and the same menu on a long press on a tile. Pulling down updates the open
  subscription alone, or every subscription on Auto (K42). The indicator sits above the list, under the head. An empty
  Home (K3): the mascot at 60% and not pressable, the empty state with «Add configuration» in main, no shelf
  (TB9).
- The provider's geo files still coming, or not here (#1012): K4's note after the traffic in the open provider's head, the
  dates giving way (TB47, TB48); Update beside the name fetches them again (K4 «Geo files of the provider», TB49). In Auto's
  head and Favourites' the note leads with the provider's name (TB50), and in Favourites' it has a Refresh of its own (TB51).

## Search (TB42, TB43)

- The F2 search under the open tile's head, as on the phone (K42): «Search in <provider>» inside a provider,
  «Search all servers» on the Auto tile, where no provider is chosen. A query hides Auto and the countries column;
  a provider's results are a flat list by ping, every server's stand by country with the provider in each row. A
  tap on a result there picks the server and opens its provider with an empty search. A tile with no server has
  no field.
- While the field is typed in over the system keyboard the shelf and the head give their room to the results,
  which end above the keyboard; both come back when the keyboard is down. The page itself keeps its size (TB15).

## A server row, Favourites and ping

- A row is a K11 row of 56: the flag, the name over the K8 protocol (or over «Connected» with a green dot, on
  the tunnel's server), the ping, and two F1 ghost icon-btn of 32, 16 apart — a ★ for Favourites, and pulse,
  which pings this server (B-0471, B-0472). They show on every row: a finger holds no focus, and on TV focus
  is what shows them. An unfavourited ★ is the outline star_outline; a favourited one is the filled star (K33).
  At rest the outline and pulse are muted-fg, a favourite's filled ★ is fg: the button column stays quiet next
  to the names. A tap on the row chooses the server (tunnel up — it reconnects); a tap on ★ puts it in
  Favourites and back at once, no toast; a tap on pulse puts a loader in the button, and the number lands in
  the ping slot.
- When Ping all ends, the servers move to their new places, and the countries' column with them (K8 «The
  servers move to their places»; the person, 2026-12-27, #1285).
- A long press on a row opens an F18 menu under the row, on the right edge above the buttons: the same in
  words («Add to favourites» or «Remove from favourites», «Check ping»), and on a server of your own also
  Rename, Edit config, Share, Send to TV and Delete (K11). The menu is there for TalkBack and for anyone who does not know
  the icons; the buttons are the quick way. The lines are drafts for the copywriter.
- Rejected: buttons only on the chosen row — marking a server would mean choosing it, and a choice reconnects;
  a long press only — Favourites would be hidden, and the person asked for them to be easy to reach (B-0469,
  8); the ping figure as the button — it cannot be found; a ⋮ on every row — a third icon where two are enough.

## Navigation

- Chosen: the F5 pill at the top of the main column, in the band with Add, QR and the bell on the right; the
  wordmark sits centred over the lead, on the mascot's axis, as on TV. The item in force is named with a word,
  and the band does not slide away — it is always in reach.
- The pill under the wordmark, as on TV (K32), is not used here. On TV it moved into the lead to gain a server
  row at rest; on a tablet the band also holds Add, QR and the bell, and the top has nowhere else for them:
  the shelf runs to the screen's edge, the head holds Update, Ping all and ⋮, and on Android the bell and Add
  stand at the top right. A band above main would stay for three icons, and the list would gain no row; the
  list here does not slide away anyway and holds about six rows at 800. The grid is the same as TV (lead and
  main; B-0478 builds it with one code), and where the pill sits is a parameter of the layout.
- Rejected: the phone's pill at the bottom — it hangs over the list's last rows and the end of the country
  column, and in landscape the bottom centre sits between the palms, farthest from the thumbs; a desktop rail
  at a touch size (56, items of 40 with a target of 48) — icons and no words (a touch has no hover tip), a
  fourth column on the left in front of the hero and another 80 off the list's width, and its own language for
  the active item (surface2 and a green icon) beside the blue pill of TV and of the phone.

## Settings and Info (TB11–TB14, TB24, TB25)

- Settings is a list and a detail, as Android's settings are on a tablet: the phone's sections as rows of 48
  in the lead (Interface, Connection, Routing, Announcements, About — the TV order, one for both shells, the
  person, 2026-12-01; TvSectionList at touch density), a section in main as the phone's F19 blocks in a column
  of 640 at the start of main, like a desktop tab: the toggle next to its label. No section title above the
  blocks — it is the one chosen in the lead. Routing, its own screen on the phone, is a section here: a list
  with a detail has no level to push a screen onto.
- Info is the K22 connection card in the lead, where the hero was; in main, the K13 tabs Logs and Routing
  Inspector and, at the right of their line, the stream's actions (Pause, Clear, Share — 32, 16 apart, as in a
  phone screen's header); under them a one-row toolbar (the level and the search; on the Inspector, the
  outcome tabs and the search); under that, the phone's rows on two lines (K23, K24), full width. A record
  opens its K25 detail in a drawer.
- Routing Inspector (TB24, TB25): the recording is a K24 status («4:12 left» while it records, «1,284 routes»
  after, empty before the first), then 12, then Start recording or Stop, an F1 secondary compact 32 — on the
  tab line where Logs has Pause, before Clear and Share (icon-btn 32, 16 apart). Under the line, a one-row
  toolbar, as on Logs: outcome tabs 4 × 72 where the level was, then the search. This is the desktop and phone
  rule — recording takes Pause's place, Clear and Share stand where they do on Logs — and both tabs keep one
  shape: the tab line ends in the stream's actions, the toolbar is the filter and the search. Before the first
  recording the outcome tabs, the search, Clear and Share are off (0.4), as in K24.
- Checked at the narrowest width: main 648 (960 × 600, TB17), in Russian, on the longest pair —
  «1 284 маршрута» and «Начать запись» after «Логи | Инспектор маршрутов» — about 16 is left between the
  tabs and the status, past the gaps; in German («Aufzeichnung starten») about 30; while recording
  («Осталось 4:12», «Остановить») the row is shorter (TB25). If the row still does not fit (a large system
  font), the Logs and Routing Inspector tabs lose their words and stay icons of 32, the name in the aria-label
  (the K13 rule); recording keeps its words.
- Rejected: recording in the toolbar after the search, as on the desktop — at 648 the outcome tabs take 288
  and recording about 240, leaving the search about 90 against an F2 minimum of 248, so the toolbar would have
  to wrap; a recording row of its own, as on the phone — 44 of the list's height (and the row is already
  shorter at 600) for two controls on a wide screen; the status in the lead under the K22 card — the status
  and the button that changes it would sit in different columns.
- A choice in Settings (Language, Mode, Engine, DNS…) opens in a drawer, not a sheet (TB13): see «Containers».

## Containers

- Chosen: in the landscape layout every F6 sheet is an F12 drawer on the right, 536 wide, from the status bar
  to the bottom of the screen, in the phone token scope (RightDrawer touch): controls 40, ← and × at 32 with a
  target of 48, rows of 48. That covers adding a config (K7, TB15), a choice in Settings, a subscription's
  detail and a record's, Share, the Add rule flow, diagnostics (K26–K28) — one rule, as on the desktop.
  Closing is ×, a tap on the scrim, or the system's Back from the first step; on a later step Back returns to the one
  before, as ← does (F12; the person, 2026-12-27, #1287). «Stop adding?» after useful work — as everywhere (F13).
- Why: a sheet of 500 in the middle of a landscape screen is a phone panel floating at the centre, and its
  handle and downward swipe sit far from either hand; with the keyboard up (≈ 320 of 800) about 430 is left
  for the sheet, and the field fights the keyboard — the B-0476 trap. A drawer starts at the top, so the
  title, the field and Paste sit above the keyboard (TB15). Material 3 on expanded also uses a side panel
  instead of a bottom one.
- As it stands: the K30 notification centre is already a right drawer on every shell (in the touch scope, like
  the others); an F13 dialog is 358, centred, as on the phone; an F8 toast is the phone's, 358, 16 under the
  status bar, centred on the screen. In portrait everything is the phone's: F6 sheets, up to 500, centred.
