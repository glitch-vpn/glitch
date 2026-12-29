# Settings (flow N)

Part of the `glitch-design-system` skill; read `../SKILL.md` first. The pages win over this digest.

**Flow N — Settings.** Frames in `screens/N-desktop-settings.jsx` and `screens/N-phone-settings.jsx`, on the window and pages of `system/settings-pages.jsx`; the step rules are `design/cross-platform/flows/flow-N.js`.
Both depths, Standard and Advanced, edit one data set: the ordered list of rule groups (My rules — the
default group, the user's own groups and each provider's group), each with its rules, Split tunneling,
Geo files and DNS; outside the groups, Catch All and FakeIp. A provider's group applies only on that
provider's servers, a group of the user's own on all servers or on the ticked groups of servers (in
Advanced); the first applying group wins, and DNS is the first applying group's that sets it; what
is in force for a server is the «What applies» view. Standard is a projection: what it cannot show is not
deleted but counted as the F1 link «N more rules in Advanced mode». Layout: at most one container level
inside a page; a section is an overline and rows; primary sections do not collapse; controls of one row
share one height and one axis; paddings only 24, 12 and 8, card padding 16 (12 on the phone), the page's
side padding 16 on desktop and on the phone; a frame shows the initial scroll, except the scrolled
steps, whose cut falls between rows. Adding in Standard is the «Add rule» wizard (F12 drawer on
desktop, F6 sheet without × on the phone). In Advanced on the desktop a rule is added and edited in an F12
drawer with the phone's form (NP31, NP32), and a group's Applies to, Geo files and DNS are rows with their
values that open a drawer or a sheet, so the page never grows under a row (B-0438). Edits take hold by themselves: while connected the app
reconnects a moment after the last one and says nothing (K16). A selected control (a segment, a chip) is
green, a selected row is a neutral `surface3` fill with no ring; an outbound choice takes its
outbound's colour. The group rows, Applies to, the reset lines, Delete and the view are drafts
for the copywriter.

| platform | frames |
|---|---|
| desktop simple (rail of two, tabs General, Connection (the connection mode alone), Routing, About, the status bar below; each tab one 656 column at the left padding 16, its sections F19 blocks; Routing is Standard: no Catch All, Geo files or table, DNS SERVER the last section; the Add rule wizard is the F12 drawer) | NS1 General, NS8 Language, NS9 Mode, NS2 Routing Standard, NS3 Add rule type, NS4 Add rule country, NS5 Add rule site, NS6 Routing Standard scrolled to its last section, DNS SERVER, NS7 About, NS10 About Open-source licences, NS11 a licence's text, NS12 Connection mode Proxy, NS13 the Proxy panel, NS14 Wi-Fi hotspot switch, NS15 Wi-Fi hotspot unavailable, NS16 General with Reduce motion on (K40), NS17 General by K43 (Advanced settings off, Home style Button, Connect button Glitch Dog), NS18 Home style List (no Connect button row), NS19 the Home style drawer, NS20 the Connect button drawer; kill switch NS24 (off, the pointer on the row), NS25 and NS28 (turning it on in two steps, the keep), NS29 (not kept: the toast), NS26 and NS27 (Launch at sign-in turned off while it is on: the toast, then Connection with the focus on the switch); NS23 About with the Telegram group |
| desktop advanced (four tabs, no status bar, each tab one 656 column at the left padding 16 with its sections F19 blocks; Routing is Advanced: the groups column 256 between 16 insets and the content column inset 16, each scrolling by itself, shown from its start) | NP1 General, NP37 General by K43 (Advanced settings on, Home style Table, Connect button Power Comet), NP18 Language, NP24 Mode, NP2 Connection, NP35 Connection mode System proxy with the panel, NP36 Wi-Fi hotspot unavailable, NP19 TLS fingerprint, NP30 Balancer strategy, NP27 Ping address, NP28 Ping address with an own address, NP29 Ping address with an address that does not read, NP15 Connection Download updates own proxy, NP16 Download updates server, NP17 Download updates server choice, NP3 Routing provider's group, NP6 Routing My rules, the DNS drawer, NP8 Routing Geo files drawer, NP33 Routing Applies to drawer, NP34 Routing DNS drawer of a provider's group, NP4 Routing text, NP5 Routing Split tunneling, Installed with the held name first, NP25 Routing Split tunneling, typed name, NP26 Routing Split tunneling, Running, NP9 Routing ⋮ of an own group, NP10 group deletion, NP11 New group, NP12 What applies, NP13 profile over http waits for Apply, NP14 entries left out, NP20 outcome — server, NP21 Route to, NP22 Route to provider's servers, NP23 Route to chain, NP31 Routing Add rule drawer, NP32 Routing Edit rule drawer, NP7 About; kill switch NP39 (on), NP40, NP41, NP42; NP38 About with the Telegram group |
| mobile (header 100, one scrolling page in the 358 column, F5 navigation of three; a section is an overline and one F19 block 12 under it, blocks 24 apart; Routing is a screen of its own with the ← header (K21); Mode in INTERFACE sets its depth and CONNECTION's rows; the Add rule wizard and New group are F6 sheets without ×, the What applies view an F6 sheet; in Advanced a rule is added and edited in a sheet, a long press selects; a group's Applies to, Geo files and DNS rows open sheets) | NM1 Interface, NM52 Interface with its choices on the page, NM53 Home style List, NM54 a finger on a tile, NM55 Power Comet picked, NM56 Light Rose picked, NM57 the scale's sheet, NM58 the scale 1.25, NM59 the page's end, NM60 the disguise's question, NM83–NM85 the page at 360 × 780 and 360 × 640, NM27 Language, NM34 Mode, NM35 Mimic to app, the disguise confirmation, NM2 Connection, NM33 Connection Advanced, NM36 Engine, NM40 Balancer strategy, NM28 TLS fingerprint, NM37 Ping address, NM38 Ping address with an own address, NM39 Ping address with an address that does not read, NM3 Routing Standard, NM4 Add rule type, NM5 Add rule app, NM6 Routing Standard scrolled to its last section, DNS SERVER, NM7 Routing Advanced text, NM23 Routing rules, NM8 Routing Advanced selection, NM24 Add rule, NM25 Add rule filled, NM26 Edit rule, NM29 outcome — server, NM30 Add rule server, NM31 Route to, NM32 Route to chain, NM9 provider's group, NM10 My rules, the DNS sheet, NM41 Applies to sheet, NM42 DNS sheet of a provider's group, NM43 Geo files sheet, NM11 ⋮ of an own group, NM12 group deletion, NM13 New group, NM14 What applies, NM15 profile over http waits for Apply, NM16 entries left out, NM17 Download updates, NM18 own proxy, NM19 server, NM20 server choice, NM21 reset to Auto, NM22 reset to Directly, NM44 Open-source licences, NM45 the licences scrolled, NM46 a licence's text, NM64 Connection mode Proxy, NM49 the Proxy panel, NM48 Turn off auth, NM50 Android blocks connections without VPN, NM51 Interface with Reduce motion on (K40); NM62 the Kill switch row not connected (no value); NM61 About with the Telegram group |
| Android TV (960 × 540; K32, K35, screens under Settings) | TV66 the TLS fingerprint choice in place (Settings › Connection itself is flow G's TV158: no connection mode on the TV), TV40 Open-source licences, TV41 a licence's text, TV93 Settings › Interface with Reduce motion on, D-pad on its row (K40), TV119 Interface by K43 (no Home style, Connect button Power Comet), TV120 the Connect button's looks in place (K43); TV165 About with the Telegram group, TV158–TV161 Start automatically (flow G), TV148–TV151 the app's own traffic (flow R) |
| tablet (1280 × 800; K36, the drawer touch in place of the sheet) | TB19 Settings › Connection, Proxy panel, TB18 About, Open-source licences; TB36 About with the Telegram group, GB1 Connection on a Xiaomi |

K-card rules of the flow (from the cards in `design/cross-platform/cards/K13-settings-page.jsx` to `cards/K21-phone-routing.jsx`):

- **K13 desktop settings page:** a tab strip of 40: K14's segmented control as tabs (`Segmented tabs`) — one row
  in a 1px `surface3` ring, radius 8, each tab 32 (`--tab`), padding 0 12, the icon 16 and the label in label
  14/20 8 apart (Tektur stays on tabs); the row hugs its labels at the left, between the page's side padding 16,
  centred in the strip. The chosen tab is K14's green plate: `accent-bg-green` fill, icon and label
  `accent-green`; the others `strong-muted`, under the pointer a `surface2` fill. The same component is the Info
  page's tabs (Logs, Routing Inspector). There is no line under the strip: the row is its own one cue. On the
  settings pages (`clear`) the strip stands 12 below the window header, its tabs 16, as far as from the left (K2); the
  Info page's strip sits under its own connection strip and has none. Simple has General, Connection, Routing and About — its Connection holds the connection mode alone (K15); advanced
  has the same four tabs with the rest of Connection. There is no DNS tab: DNS is part of Routing. **Page column:** General, Connection,
  Routing and About are one 656 column at the left edge, in the simple and in the advanced window alike, the
  page's padding 16, 24 under the tabs. Each section is one F19 block (`SettingsGroup`, `surface` fill, no ring, radius 8): rows 40,
  or 48 with a second line (`density` `desktop`, padding 4 12), between them a `border` line inset 12. A control
  stands at the row's right padding — 12 from the block's edge: toggler, segments, theme swatches, select; a tall
  control (the scale) grows its own row. A chosen value (Mode, Language, a balancer strategy) is the second line
  under the label and › stands at the right padding, as on the phone. Settings text is not cut: the label, the
  value and the description wrap and grow the row. A section's title (Announcements) is an overline over the
  block, 12 above it; blocks 24 apart. **Field row** (`FieldRow`: a routing group's DNS servers and records): the
  label in a 240 column centred on the field's first 32 line, the field takes the rest of the column, padding 8 0,
  no gap between rows. One setting is a row, never a card (F19). The phone's page is F19 groups (K13's phone half):
  rows from 48, from 56 with a second line, padding 8 12, between rows a `border` line inset 12; the label, the
  chosen value and the description wrap and are never cut, and the value stands as a second line under the label,
  not at the right (F19, wrap); `SettingCard` (`surface`, no ring, radius 12 on the phone and 8 on the desktop,
  padding 12, a 32 header) is only for a thing with its own content and state: the K22 connection card.
- **K14 engine and balancer strategy:** one per engine, for the pools that engine runs — across all providers and
  inside one. Auto rows (K10–K12) have no strategy menu and no strategy caption (K39). Desktop advanced: under Engine one row per
  engine, «Xray balancer» and «Mihomo balancer» (`vpn_lock`), each a row as Mode is
  (`BalancerStrategyRow` with `density` `desktop`): the label naming the engine, the strategy in force as the
  second line and › 12. Under Engine Auto both rows stand, one under the other; with an engine pinned, only its
  row. Simple has no rows of its own, as it has no Engine: the ones chosen in advanced apply. Phone: the rows
  (`BalancerStrategyRow`) follow the Engine row (below) in the CONNECTION group, only in Advanced (B-0368), and
  follow it as the desktop's do — under Auto two, Xray balancer then Mihomo balancer, with an engine pinned only
  its row; after them stands TLS fingerprint (K15). The strategy in force is the second line and ›, as Engine's.
  A tap opens (B-0425; NP30, NM40) the F12 drawer on the desktop and the F6 sheet without × on the phone, titled
  with the row's label (`vpn_lock` in the sheet), the engine's strategies as K16 choice rows — the radio and the
  name, 48 apart 8 in the sheet, 40 with no gap in the drawer, the one in force marked by the radio, no
  descriptions, footer or nested card (`BalancerStrategyChoices`, one body for both engines). A pick applies and
  closes, with no Save, as Mode and Engine do; the one in force only closes; closing without a pick keeps the
  strategy. In Standard there are no rows, and the strategies chosen in Advanced stay in force. Xray: Default,
  Least ping, Random, Round robin, default «Least ping». Mihomo: URL test, Fallback, Load balance, Load
  balance (hash), default «URL test», the engine's own strategy. The row labels are proposed on the page;
  the person approves the text.
- **K14 Engine on the phone** (B-0411, `EngineRow`, `EngineSheet`; NM36): Advanced only, a row of the
  CONNECTION group under Disable UDP (K15), drawn as Mode is: icon `build`, the label Engine, the current
  engine as the second line (Auto, Xray-Core, Mihomo — body-s `muted-fg`) and › 12. A tap raises the F6
  sheet without × «Engine» (icon `build`): three K16 choice rows, 48, 8 apart — the radio and the engine's
  name; the current one marked by the radio, no fill; no footer, no descriptions. An engine the build does
  not link is a row at 0.4 with «Not in this build» (body-s `muted-fg`) at its end: a phone has no hover
  for the desktop's hint. A pick applies the engine at once and closes the sheet; a pick of the current
  one only closes it; swipe down, Back or the scrim close it with no change. In Standard there is no row
  and the engine Advanced pinned stays in force: leaving Advanced writes only the mode, on the phone and on the desktop. The engines'
  names are their own, as in About; the row's «Auto» is a draft (the desktop segment's is «AUTO»).
- **K14 desktop rows** (`EngineDesktopRow`, `ThemeDesktopRow`, and `density` `desktop` on `ModeRow`,
  `LanguageRow`, `BalancerStrategyRow`, `ScaleRow`): General is one F19 block of 40 rows; the Engine segments
  and the theme swatches are the row's control, 12 from the block's edge; the scale's slider fills the row
  (`SETTINGS_COLUMN − 24`). The Reduce motion row (`ReduceMotionRow`) is the last row of General, after Interface scale, a
  F3 toggle in the row's control. Where K43 is drawn (NS17–NS20, NP37) Home style and Connect button stand in a block of their own before it and
  Advanced settings is the first block; K42's frame LS3 still draws the older «Server list on Home» switch (`PlayHomeRow`, `rows_view`, a placeholder
  with no description; `areas/servers.md`, *Home with Play*), which K43 supersedes.
- **K14 controls:** the UI-kit has no segments or select — K14 defines them. **Segmented:** a row 32 on
  the phone and 28 on the desktop in a 1px `surface3` ring, radius 8; with `tabs` it is the desktop's tab
  strip (K13, the Info page's too): the same row with each segment sized as a tab — 32 (`--tab`), padding
  0 12 hugging its label, the label in label with the option's `icon` 16 before it, gap 8, the icon in the
  label's colour; `role` tablist and tab; on a filled container (an F19
  group: Priority on the phone) a `surface2` plate with no ring, a segment under the pointer
  `surface3` — the container keeps one cue. Segment padding 0 12, width from 88, the label
  on one line in label-s, in a row of 40 in label; words and product names (Engine: AUTO, XRAY-CORE…) are
  never mono, code-s only for the Domain Strategy values, which are config identifiers. The selected
  segment is one for every choice but an outbound (Engine, Domain Strategy): `accent-bg-green`
  fill, label `accent-green`; the others `strong-muted`, under the pointer `surface2` on a container. An
  engine not in this build is 0.4 with the hint «Not in this build».
  **Segments that do not fit** (#784, the person, 2026-12-16; `SegmentedForm` in `K14-segmented-forms.jsx`), one rule for
  this switch and K16's outbound one: one row while every label fits its natural width, then even rows while every label
  fits its cell, then a column with the check; a label beside the switch moves above it before the switch leaves its one
  row. Natural width = label at the text size in force + padding, without the least width of 88. In order:
  (1) the natural widths add up to ≤ the room beside the label → today's row; (2) ≤ the whole column → the label above, at
  the left, 8 over the switch, still one row; (3) four choices or more and the widest natural width ≤ (column − (c − 1)) / c,
  c = half the choices rounded up → two rows; (4) otherwise the column. Two or three choices go from one row to the column.
  Tabs are outside the rule (their strip drops to icons).

  | | K14 plain | K16 outbound |
  |---|---|---|
  | split of even rows | first row c, second the rest: 4 → 2 and 2, 5 → 3 and 2, 6 → 3 and 3; the cells of a row equal across the whole width | the same |
  | row height, one row and even rows | own height (32 phone, 28 desktop, or given) + growth of one 16 line: 32 / 38.4 / 48 at 1.0 / 1.4 / 2.0 | 32 (24 in a list) + growth of one 20 line: 32 / 40 / 52 (24 / 32 / 44) |
  | row height, column | `--control` (40, 32) + the same growth: 46.4 at 1.4, 56 at 2.0 | 48 at 1.4, 60 at 2.0 |
  | whole, 2 rows | 77.8 at 1.4, 97 at 2.0 | 81, 105 |
  | whole, column of 4 (of 5) | 188.6 (236) at 1.4, 227 (284) at 2.0 | 195, 243 |
  | padding | 0 12 in every form | 0 8 in rows, 0 12 in the column |
  | separator, between rows and between a row's cells; none in one row | 1px `surface3` | a 1px gap showing the ground |
  | track | radius 8 on the outer corners only; 1px `surface3` ring over it, adding no size, or the `surface2` plate with no ring | radius 8 on the outer corners only, no ring |
  | column | label at the left, `check` 16 at the right in the label's colour, at least 12 apart; the check does not grow with the text; a wider label wraps | the same, the check `bg` |
  | width | one row as today; rows and column fill the column's width | one row its natural width; rows and column fill |
  | pressed | `surface3`, on the plate `border` | the fill holds |
  | focus | 2px `focus` inside the edge, flush, 8 round at the track's corners, else square | K16's ring outside the segment, over every neighbour |
  | disabled | 0.4, the whole switch or one choice | an outcome a rule cannot take is left out |

  One row that fills its width keeps equal segments while each holds its label; a longer label takes its natural width and
  the others share the rest equally. The app's text line is a whole pixel (`textRowExtent`), so a row may stand up to 1
  taller than these numbers.

  **Mode** (B-0370, `ModeRow`; **since B-0618, q67, 2026-12-02 it
  becomes the Advanced settings switch of K43 — it only opens the advanced settings on every tab and no longer chooses the layout, the Home is chosen
  by Home style and the button's look by Connect button; what follows is the row as drawn and approved before**)
  is the first row of General in both desktop modes, where it switches the home and the
  Connection tab as well as the depth of Routing; on the phone it is the first row of INTERFACE and changes
  the depth of Routing (DNS is part of it) and the rows of CONNECTION (K15, B-0368). It is a row as
  Language is: icon `tune`, the label, the current mode as the row's second line (body-s `muted-fg`; the replica
  and K13 draw it so on the desktop too, while K14's own card text still says «at the right, before ›») and › 12. A tap opens the F6 sheet without ×
  on the phone (NM34) and the F12 drawer in both desktop modes (NS9, NP24), titled Mode. The body is the
  two modes as K16 choice rows with a description: the radio, the name in row-title, under it a body-s
  `muted-fg` line saying what the mode shows; 56 on the phone and 48 on the desktop, the description
  wraps and is never cut; the current mode is marked by the radio, no fill; no footer and no nested
  card. The descriptions are the platform's own, since a mode changes different things (DRAFTS until the
  copywriter): phone — Standard «Routing lists and a DNS server», Advanced «Rule groups, DNS and
  connection settings»; desktop — Standard «Server button and routing lists», Advanced «Servers table,
  rule groups and connection settings». A pick applies the mode at once and closes the container; a pick of
  the current one only closes it; closing without a pick leaves the mode: swipe down, Back or the scrim on
  the phone, ×, Escape or the scrim on the desktop. **Select:** the F2 field box (`bg`,
  `strong-muted` ring, hover and open `fg`), `--control` tall — 40 on the phone, 32 on the desktop — the
  value in body 14/20, `keyboard_arrow_down` 12 `muted-fg`; opened, an F18 panel 4 below at the field's
  width, items 48, the current one with `check` `accent-green`.
  **Language:** the row shows the current language and ›. It opens the F6 sheet without × on the phone
  (NM27), the F12 drawer in both desktop modes (NS8, NP18). Title Language; six native language names
  as F18 items, 48 high on phones and 32 on desktop, the current one marked with `check` `accent-green`; no nested card or footer.
  Choosing a language applies it and closes the container; choosing the current one only closes it.
  Dismissal keeps the selection: swipe down, Back or scrim on the phone; ×, Escape or scrim on desktop.
  **Theme swatches:** four, `--control` tall (32 desktop, 40 phone), radius 8, glyph 16; 12 apart and
  together on every shell — on the phone from the start of the tall row under its label, never spread across it
  (B-0601, the person, 2026-11-30); no ring at rest — the swatch is its own colour
  (`main-*-theme`, the same in every theme); a ring only on the one in use, `accent-green`, and `fg` on the
  one under the pointer. **Scale:** a 4 track in the four accents, 12 inset, points 12 → 18 with a ring in their accent;
  the selected one an `accent-green` fill 14 with its value in `accent-green`; the values in code 14/20
  under the points. Keyboard focus is on a point, not on the column of a point and its value: the F1 ring, 2px
  `focus` (`strong-muted`), offset 2, round, round the point alone, the value under it unringed; the arrows move the
  choice from point to point and the focus goes with it. **Mimic to app** (phone and tablet, «Disguise as app» in the app): tiles 96 wide, radius 8, padding 8, 12 apart, down to 8 where three in a line need it (360), an app icon
  32 over the name in label-s; no fill or ring, only the selected tile has the `accent-green` ring, as
  the swatch. **The page on the
  phone and the tablet** (`PhoneInterfaceStyled`; NM52, NM83–NM85, TB11; #1239, the person, 2026-12-27): its choices stand in place, in the desktop's blocks 24 apart —
  Home style and Connect button; App theme (the swatches 12 under the label, the name of the theme in force as the row's second line; at the row's end in a
  column of 500 or more), Interface scale, Reduce motion; Mimic to app last. Tall rows: padding 12, the label line, the control 12 under it. A pick applies at once
  and nothing closes; a tile under a finger is `surface3`. Only Interface scale is a value row with a sheet (NM57). **Switching the disguise asks
  first** (B-0378, `MimicDialog`; NM35): a tap on a tile other than the active one opens a neutral F13
  dialog over the settings, since Android closes the app's window when the launcher identity changes —
  the tunnel's service lives on in the same process. The icon `visibility_off`, `fg` on `surface2`; the
  title «Switch to Fast Weather?», Cancel and Switch (F1 primary). The body follows the session while open.
  «The app closes.» alone without a session (NM60), also while connecting. While connected or switching,
  add «The VPN stays on.» (NM87) or «The proxy stays on.» (NM86) according to the live session.
  The ring stays on the tile in use. Cancel keeps the disguise, Switch applies it.
- **K14 disguise on Android** (proposal #61, NM99–NM105). The row is limited to the Home screen.
  Before switching to a disguise, add «Android still shows Glitch in notifications and the app list.»
  Keep the live session sentence. Change the notification at once, the session name at the next
  connection, with no reconnect. See `notifications.md`.
- **K14 Reduce motion** (B-0579; the person approved the row and its frames NS16, NM51, TV93 on 2026-11-30, q32). A row
  with an F3 toggle turns on the Reduce motion look (K40): the still wordmark and the still mascot. The mode only stops, it swaps nothing (B-0618,
  2026-12-02); which look Connect takes is the Connect button row (K43). It
  stands after Interface scale: on the phone last in the block of the app's look, on the desktop last in General, on the
  TV after App theme. The label is Reduce motion («Меньше анимации»), the person's term (2026-11-30, q33); the icon `speed`
  (`REDUCE_MOTION`: `{ icon, label, description }`, the strings are lib/i18n's `settings.reduceMotion`). The line under the label approved
  2026-11-30, «Still logo, power button instead of the mascot», is no longer true — the pages say so, and K43's frames carry the draft «Still logo
  and Connect button» until the copywriter. The toggle shows the look in force: until the person
  touched it, the device's verdict (on for a weak device — Android's low-RAM flag or under 1.5 GiB — or with the system's
  animations off, q35); once touched, the person's choice. Rejected: a third value Auto as
  a segment (the person asked for a toggle, and Auto is the state before the first touch, not a choice); a second line «On for
  this device» (repeats what the toggle shows). Rejected terms: «Simple mode» («Простой режим»), the first approved term, which
  the person replaced with Reduce motion (q33); «Lite mode» («Lite» is not used in the product); «Light look» (collides with
  the themes Light Neutral, Light Rose and Light Cyan). `PhoneInterfaceStyled({ …, reduceMotion })`, `GeneralRows({ …, reduceMotion })`,
  `TvInterfaceBody({ focus, reduceMotion })` and `MobileSettings({ …, reduceMotion })` draw it on; off unless the frame shows it
  on. Frames: NS16 (desktop), NM51 (phone), TV93 (TV).
- **K43 Home style and the Connect button** (`design/cross-platform/cards/K43-home-style.jsx`, rules `K43-home-style.rules.md`; B-0618; approved
  2026-12-02, q70; frames NM52–NM55, NS17–NS20, NP37, TV119, TV120). The person's decision (2026-12-02): which Home the app opens on is the setting
  **Home style**, the look of the connect button is the setting **Connect button**, and Reduce motion (K40) chooses neither — it only stops things. The
  words are drafts until the copywriter.
  - **Home style:** Button — the large Connect button, the servers and providers in a sheet or a drawer; List — the servers on the page itself and
    Connect in the bottom bar as Play (K42, `areas/servers.md`); Table — the advanced servers table with the button in the right column (K5, K12),
    on the desktop only (the phone and the tablet offer two tiles). **Connect button:** Glitch Dog (the F4 mascot) and Power Comet (K40); the list grows
    (seasonal looks and looks for fun later). Default: Glitch Dog; on the TV Power Comet. Both rows replace K42's «Server list on Home» switch: List is
    that Home. No users yet, so no migration from the old settings.
  - **Advanced settings is a switch, not a row of two values** (the person, q67): the old Mode, Standard | Advanced, only opens the advanced settings on
    every tab and no longer chooses the layout («Advanced is in fact not an interface setting but the usage mode globally»). An F3 toggle row, the line
    under the label a draft «Routing, DNS and connection in full». It stands first and apart from Interface: it opens settings on all tabs rather than
    changing a look. Rejected: in the group Interface (not an interface setting); a tab of its own (one row on a tab); at the end of the page, as
    «Advanced» in the system settings (it decides what shows above and must come before).
  - **The row.** The tiles stand in place on every shell, 12 under the label's line in a tall row (NM52, TB11, NS17, NS18, NP37); a press applies at once, and
    under List the Connect button row leaves. The phone's sheets and the desktop's drawers are gone (the desktop 2026-12-02, the phone and the tablet
    #1239, 2026-12-27: Interface is a page of its own now). Rejected: a small thumbnail beside a value (at 24–32 px the Home's blocks are lost and the dog is a blot).
  - **The tiles** are Mimic to app's (K14): 96 wide, padding 8, radius 8, the picture over the name in label-s; at rest no fill, under the pointer
    `surface2`, the selected one the ring `picked` (`accent-green-fg`), the name stays `fg`. They stand from the column's left edge, 96 each. Rejected:
    stretching them to the row's width (the width would depend on the number of looks, and the list grows) and centring the row. Three to a line on the
    phone; further ones wrap.
  - **A Home style thumbnail** is a scheme of the Home, not a reduced frame (at 80 px the rows and text turn to noise, the mascot to a blot): a `bg` screen
    in a `border` ring, in it `surface3` blocks and only what tells one Home from another; the connect button blue as the mascot and the comet at rest
    (`accent-bg-blue` in an `accent-blue-fg` ring), Play a dot of `accent-blue-fg`. The phone's screen 44 × 88 (the proportion 390 × 844), the desktop's a
    window 80 × 56 with the rail at the left. Rejected: segments Button | List | Table (they do not fit the phone's row, and words without a picture do
    not say how the Homes differ); a list with a description of each Home (the person asked for thumbnails).
  - **A Connect button thumbnail:** each look at rest on a 56 plate of `bg` in a `border` ring: the mascot D 40 with no word (the visor 1.2 D, the lens
    `accent-bg-blue`), the comet a `border` track round a 16 `accent-blue-fg` sign (about 45 %, as the real button). The dog is the derived variable
    `--mascot-thumbnail-dog` (`divider` in dark, `brand-blue` in light; Colour tokens) and the visor frame `accent-blue-fg` (in dark the same `brand-blue`):
    at 40 px the dog's stripes are a pixel wide and merge with the plate, and the frame's weight holds the dog at full height. `divider` in dark is a
    grey dog about 5:1 on `bg`, the frame and the lens stay blue and stronger than the dog, the tone of the comet's sign beside it; it reads on `bg` in
    all four themes. Rejected for dark: `border` (hardly lighter than `accent-bg-blue`: a dim dog), `muted-fg` (the dog brighter than the frame, the visor
    lost), a mix of blue and grey (a new colour, not a token). Rejected earlier: a `surface2` or `surface3` plate under the dog (pale blue on grey of the same
    brightness vanishes the same); `brand-blue` for dog and frame (the frame merges with the dog); `accent-blue-fg` for the dog (in dark it is `brand-blue`,
    the dog brighter than the frame and no longer the rest look); an outline of the silhouette (the mask has none).
  - **When the Connect button row shows:** under Button and Table, whose Homes carry the large Connect (the table's in the right column over K5's
    details). Under List there is no row: Connect is Play in the bottom bar (the person, 2026-12-02). Rejected: always, disabled at 0.4 under List (a
    setting that changes nothing, and explaining it is one more line).
  - **Where the rows stand.** Phone: General holds Language and Advanced settings, and Interface is a page (K14, above). The tablet's has Advanced settings
    over it and Language first in the second block (TB11).
    Desktop, tab General: the first block Advanced settings and the rows it opens (Engine and the balancer strategies when on); the second Home style and
    Connect button; the third Language, App theme, Interface scale, Reduce motion; below, the providers' notifications as before (NS17, NS18, NP37). TV: no Home style row (the TV's Home is one, the shelf); Connect button is a value row, OK opens the choice in place with a
    thumbnail per look (28 — small: the word carries the choice, the picture hints; if the looks grow, the TV should get the phone's tiles), default Power
    Comet (TV119, TV120); there is no Advanced settings on the TV, as before.
  - **Open:** what Table under Standard and List under Advanced change on the Homes themselves, and the Info tab on the desktop in both modes — the next
    round (screens). The names Home style, Connect button, Advanced settings, the looks and the line under Advanced settings are drafts for the copywriter.
  - **Replica code:** `HomeStyleRow`, `ConnectButtonRow`, `AdvancedSettingsRow`, `HomeStyleChoices`, `ConnectButtonChoices`,
    `HomeStyleThumb`, `ConnectLookThumb`, `PickerTiles`, `showsConnectButton`,
    `PhoneGeneralGroup`, `PhoneInterfaceStyled` (`K43-home-style.jsx`).
- **K15 connection:** desktop (the rows below are advanced only; simple's Connection tab holds the connection mode
  alone, and what advanced set stays in force there, B-0368): one F19 block (K13; `density` `desktop`, a replica comment says so; the K15
  card's own Desktop text still describes 240-column rows, see the report) of rows 40, 48 with a description —
  HWID «Share HWID with providers»
  «Lets providers enforce device limits» (a tall row, below), IPv6 «Prevents IPv6 leaks» (in a proxy mode no line, below), UDP with no description, only a
  `danger` line «Breaks QUIC, DoH and WebRTC» — an icon, the label, the description under it in body-s
  `muted-fg`, the F3 toggler at the row's right padding. Defaults: HWID on, IPv6 and UDP not disabled.
  **HWID** (#1179; NP47–NP52, NM75–NM79, NM81, NM82): 12 under the switch's line the number in code-s `fg`, and at its end two ghost
  icon-btns 8 apart, change (`reset`) and copy. The number starts level with the row's text where it fits so on one line, else at
  the icon's edge (a phone narrower than 399), and wraps rather than being cut. Only the switch's line toggles. Copy and a change are confirmed
  by a check on their button for 1 s. Changing asks in a destructive F13, switching off in a neutral one, switching on asks
  nothing; not shared, the number stays in `muted-fg`.
  **TLS fingerprint** (B-0132, DRAFT) under Disable UDP: a row of the same block, «Replaces the one each
  server sets», and at the end, 12 from the block's edge, the K14 select 200 × 32; an open select hangs over
  the block's edge, so the block does not clip then. The default «From the server» — each server takes the
  fingerprint from its own link; then the uTLS names of the engine (`fingerprintsFor`): under Engine Auto
  those both Xray-Core and Mihomo list (chrome, firefox, safari, ios, android, edge, 360, qq, random,
  randomized), so the choice holds on whichever engine connects; with an engine pinned, its list (Xray
  also randomizednoalpn, unsafe; Mihomo chrome120, firefox120, safari16). Opened, an F18 panel under the
  field at its width, items 32, the current one with `check` `accent-green`. With Engine AmneziaWG there
  are no fingerprints: the select is 0.4 and the description reads «Not used by AmneziaWG». The provider's
  choice in the subscription details (CONNECTION, «From the settings» by default) overrides the setting for
  that provider's servers (B-0133); a name the connecting engine does not know is not passed, the server
  takes the fingerprint from its link. **Ping address** (B-0391, B-0421, DRAFT) under TLS fingerprint: the address
  the core probes through the tunnel — every ping, and with it the connection's liveness check and a
  balancer's health check. A row of the block, the phone's: the label, the address in force as its second
  line in code-s `muted-fg` (wrapping at its tokens, never cut), under it the description «Also used to check
  the connection» (DRAFT), › 12 at the right padding. While no address of the user's own is set, the one in force is the
  default, https://www.google.com/generate_204 — the first of the diagnostics' check addresses (K26). The
  default is not marked on the row: the pages tell a default value only by the placeholder's tone in a
  field (K17), and a row's value is `muted-fg` already; whether the default or the user's own is in force
  is told by the choice in the drawer. The whole row opens the F12 drawer «Ping address» (below, «Ping
  address panel»). Simple has no row: the value set in Advanced acts there too. **Download updates** (B-0315, DRAFT), the last row, under Ping address: the current
  route as its second line, «Subscriptions and geo files» under it, › 12; the whole row
  opens the F12 drawer «Download updates» with the same choices as the phone's sheet — K16 choice rows 40
  with no gap, the proxy field and the server button with «Change» under the chosen choice, indented to
  the label; the drawer has no description line, it is on the row; «Change» replaces the drawer's content
  with the provider choice and ← (SS3, SS4).
  **Phone:** the CONNECTION section is one F19 block whose rows depend on the mode. Standard — two rows:
  Kill switch and Background downloads on Wi-Fi only. Advanced — Kill switch, then the HWID (the tall row, above), Disable IPv6, Disable UDP (rows 56 with an icon, a label, a description line and a toggler;
  UDP's line in `danger`), then Engine (K14, B-0411; NM36) — the engine as the second line and ›, which
  raises the F6 sheet of engines — and right after it its balancer strategies (K14), rows 56 with the
  value as the second line and ›, opening a sheet (NM40): under Auto Xray balancer and Mihomo balancer, with an engine pinned its
  row alone; then «TLS fingerprint» (`shield_lock`), a 56 row with the value as the second line and › 12,
  which raises the F6 sheet without × «TLS fingerprint» as Language does — «From the server» and the
  names as F18 items 48, the current one with `check` `accent-green`, a choice applies and closes it; the
  names follow the Engine row as on the desktop: under Auto those both engines list, with an engine pinned
  its list. Then Ping address (icon `pulse`), a row with the address in force
  as the second line in code-s `muted-fg` (wrapping at its tokens), under it the description «Also used to
  check the connection» and › 12, which raises the F6 sheet without × «Ping address» (below); then 48 «Background downloads on Wi-Fi only», and last Download updates.
  HWID, IPv6, UDP, the engine, the fingerprint, Ping address and the balancer strategies are Advanced
  settings (B-0368, NM33), on the phone and on the desktop; the engine Advanced pinned stays in force in Standard (K14). What
  Advanced set stays in force in Standard — the rows are hidden, their values are not reset, and the
  strategy chosen in Advanced decides how Auto picks in Standard too;
  Standard writes nothing about a hidden setting that is on, no row and no mark, as simple on the desktop
  writes nothing about the Connection tab.
  **Kill switch** (B-0379, DRAFT), the first row of CONNECTION in both depths: icon `block`, the label «Kill
  switch», the description «Set in Android VPN settings», at the right the state — «On» or «Off», body
  `muted-fg` — and ↗ 12 (`arrow_outward`): the row leaves the app. There is no toggler: Android keeps
  traffic from flowing without the VPN only through its own Always-on VPN with «Block connections without
  VPN», which the user alone turns on, and the app cannot. A tap on the whole row opens the system's VPN
  settings (`Settings.ACTION_VPN_SETTINGS`); with the VPN consent missing it asks for it first (K45, OM21–OM24). The state is what the service learns from the system (Android
  10 and later: always-on and lockdown), and Android answers only while the app's tunnel is up. Connected: «On» when both are on, otherwise
  «Off». Not connected, and on Android 9 and earlier, there is no value: the row holds the description and ↗ only (NM62), since «Off» would be a
  guess (B-0379, as built); rejected: the system's secure settings, which throw SecurityException for an app from Android 12. Back from the
  system settings, a connected row shows the new state (`KillSwitchRow`; NM2, NM33, NM62). The tablet draws the same row (GB1); the TV has none. **Background downloads on Wi-Fi only** (DRAFT,
  B-0324), an app-wide setting in both depths: off by default — a background geo-file refresh runs on any network; on — it waits
  for Wi-Fi (an unmetered network); a download the user starts (Refresh, a new rule) always goes on any
  network; icon `mobiledata_arrows`, F3 toggler, a tap anywhere on the row toggles. The phone has no General
  tab — the settings home is the general settings and INTERFACE is only the look — so the row stands beside
  Download updates; the desktop has no switch, it always counts as an unmetered network and downloads in
  the background on any network. In Advanced, last: **Download updates** (B-0315), a 48 row, icon `download`,
  the current value (Direct, Through my proxy, Through a server) and › 12, which raises the F6 sheet
  without ×. The sheet: a body-s `muted-fg` line «Subscriptions and geo files», 12 under it three K16 choice
  rows 8 apart — radio and label; a choice applies at once, no footer. Under the chosen one, indented to the
  label (40), what it holds: Through my proxy — the F2 field in code, the proxy address on one line with
  the scheme, login and password inside (`socks5://user:pass@host:port`), 4 under it the schemes line
  «http://, https://, socks5://», which is also the field's message line (on an error the reason in `danger`
  stands in its place); Through a server — the chosen server as the home's button (select-server-btn on a
  `surface2` plate, as in What applies): flag, server, provider, ping, ›. The server is part of the choice,
  not a setting of its own. The button replaces the sheet's content with the home's choice — Choose a
  provider with ←, then the provider's servers with ← (K10, K11) — and a pick returns to the choices; a
  server or the provider's Auto (`vpn_lock` 16 in the flag's place) can be taken. The choice holds until it
  is changed. A provider's server gone with a subscription update — the choice becomes that provider's Auto,
  F8 warning toast «Updates now go through Example VPN Auto»; a server of the user's own deleted — the choice
  becomes Direct, toast «Updates now go directly»; no action, 3s, over the settings. Standard has no
  Download updates row: updates always go through Auto across the user's servers. On Windows the same
  setting is the Connection tab and the drawer. Icons: `block`, `person_alert`, `globe_2_question`, `phone_cancel`.
  The toggler and checkbox are the F3 replicas in `system/F3-toggles.jsx`; the whole row toggles, with the F19 hover
  and pressed.
- **K15 connection mode (B-0030, the strings are drafts):** the first block of Connection — «Connection mode»
  (`lan`) with K14 segments: on Windows VPN, Proxy, System proxy; on Android VPN and Proxy (no system proxy). A TV
  has the VPN alone and no such block (the person, 2026-12-22, #34): the proxy is open to its own device only, and what a TV
  runs has hardly a place to enter one; settings received or restored leave it on the VPN. On
  the desktop it is the Connection tab, in simple and advanced alike (in simple the tab holds only this block,
  NS12); on the phone the first block of CONNECTION in both depths, the segments across a tall row (NM64). In a proxy
  mode Standard's mode row has one line in body-s `muted-fg`, «Apps that don't use the proxy connect directly» (NS12,
  NS35, NM64, TB19; approved 2026-12-22, #34); a warning takes its place, and Advanced has none. The
  list holds the segments only: in a proxy mode one row «Proxy» stands under them, with what is in force as its
  second line — the address for apps in code-s, and «Auth» or «No auth» — and ›; the whole row opens the panel
  (below). No field is in the list. Home has no switch: K9's status and, in advanced, K4's chip show the mode.
  In advanced the former connection block stands 24 under the mode's block.
- **K15 Proxy panel:** the row «Proxy» opens «Proxy»: the F12 drawer on the desktop (NS13 simple, NP35 advanced), the
  F6 sheet without × with `devices` on the phone (NM49), the touch drawer on a tablet (TB19). One F19 block: Port (an F2 field in code on one line, with its message line), Auth (on by
  default, the credentials generated), Login with copy, Password with reset and copy. System proxy has Port alone:
  Windows' setting has no place for a login (NP35). No footer: the field is written when it loses focus, a choice at
  once. A copy is confirmed by the button itself (NS13 — the login, NM49 — the password). The proxy is open to this device
  alone; «Listen on» waits for after v1 (`design/explorations/34-listen-on.html`). A port another app holds: «Port in use
  by another app» in danger as Port's second line (NS31, NM63).
- **K15 Auth off:** a tap on Auth's toggler asks once — a neutral F13 dialog over the sheet (NM48; 400
  over the drawer on the desktop): `key` on `surface2`, «Turn off auth?», «Any app on this device can use the
  proxy.», Cancel and Turn off (F1 primary). Neutral: nothing is lost and it switches back. Turn off removes the
  Login and Password rows; turning on again brings the previous ones back.
- **K15 Android lockdown (NM50, phone only):** when the app's network reports blocked (`onBlockedStatusChanged`) in
  Proxy, or the last VPN session saw lockdown, a warning stands 8 under the mode's segments: `warning-mark` 12 and
  «Block connections without VPN is on» in body-s `warning-fg`, the system switch's name. The Kill switch row reads
  On and ↗ opens the system VPN settings. The mode can be kept: a warning, not a ban.
- **K15 the kill switch in a proxy mode (approved 2026-12-22, #34):** it belongs to the VPN alone, so its row stands in Proxy
  and System proxy only while it is on, with «Kill switch blocks the proxy» as the mode row's warning (NS30, NP43), and
  leaves when it is turned off, the focus going to the chosen mode (NS12, NP44). On the phone and the tablet the row stands
  only while Android reports the block (NM50; otherwise NM64, TB19). Rejected: the row locked while off; no row and a
  «Turn off» link in the warning (`design/explorations/34-proxy-kill-switch.html`).
- **K15 Disable IPv6 in a proxy mode (approved 2026-12-22, #34):** the row stays with no line under it (NP35, NP43, NP44; the
  phone and the tablet the same), a one-line row, 40 on the desktop and 48 on the phone: other programs' IPv6 goes direct,
  so «Prevents IPv6 leaks» is said in VPN mode alone. Rejected: the row gone, since the switch works; another line.
- **K15 Wi-Fi hotspot switch (Windows only, B-0486; K37, flow H):** the last row of the mode's block on Connection,
  simple and advanced — «Wi-Fi hotspot» (`wifi_tethering`) and a toggler, nothing more: the network, the password, the
  block without VPN and the devices are the hotspot's screen (K37: one F19 facts row with › that opens the «Wi-Fi network» drawer with Save, the «Block connections without VPN» switch, «Share Wi-Fi» with the QR code and copyable credentials, and DEVICES). While it is on, the rail carries the hotspot's item before settings (NS14,
  under the pointer). It works in every mode: in Proxy and System proxy there is no tunnel, and the screen's block
  switch decides what the devices get (NS12, NP35 — the toggler is available). Where Windows gives no hotspot the
  toggler is locked: 0.4 and off, the reason as the second line: «No Wi-Fi adapter» (NS15), «Turned off by your organization»
  (NP36; advanced, the former connection block under the mode's), «Not supported by the Wi-Fi adapter», «Not
  available in this edition of Windows». No rail item then. Under the kill switch the hotspot's block switch is held on and disabled (flow H step 9).
- **K15 Kill switch on Windows (B-0186, approved 2026-12-09, q159; the lines are drafts; flow N steps 76, 78, 79, flow S step 29):** no traffic leaves outside
  the tunnel while the switch holds. The service holds it in WFP for the whole PC from the moment the switch is on until it is off — through Disconnect,
  Quit, a failed engine, a service update and a restart (B-0179, q121); only the switch, the Start menu's repair item or the uninstaller release it. The row is an
  F3 toggle «Kill switch» (`block`), applied at once in both directions, connected or not, with no Reconnect — the first row of the connection block, the
  phone's place: in simple that block holds it alone, 24 under the mode's, with the line «No internet while the VPN is off» (NS24); in advanced it stands over
  Share HWID with no line, the term says it (NP39). Rejected: a row of the mode's block beside the hotspot; a block of its own in advanced; advanced only.
  **Turning it on asks once** (NS25): a neutral F13 dialog, block on `surface2`, «Turn on kill switch?», «Apps reach the internet only through the VPN, even
  after you disconnect or restart. Glitch also launches at sign-in. If the app does not open, search the Start menu for Kill switch.», Cancel and Turn on
  (F1 primary); the Start menu's item is «Turn off Glitch kill switch». Turning it off asks nothing. **The keep** (B-0701, approved 2026-12-10, q171): turned on
  from a remote session the block can cut it, so turning on takes two steps — NS25 shows the first run's step bars (K44, K16's `StepSegments`, F13 «steps») over
  the icon, Turn on turns the block on at once and the same card becomes «Keep kill switch on?», «Turns off in 12 seconds unless you keep it.» (the K15 rules' specimen; flow N step 79 and the NS28 label say 15 — the number in
  `fg`, tabular figures, once a second, no motion), Turn off on the left (where the focus lands) and Keep (F1 primary) (NS28). The service holds the 15 s deadline, so
  a closed app, a restart or a reboot before Keep lets the block go. With no answer the row reads off and the F8 warning toast «Kill switch is off. It was not
  kept.» says why (NS29, NP42), with no action; Turn off pressed raises none; a revert the app did not see shows the toast once at the next open (q172). The keep is
  asked only when the switch turns on. Service not running: the toggle locked off at 0.4, «The VPN service isn't running» as its line; a portable build has no row.
  Local networks stay reachable under the block (no «Allow local network» row); in Proxy and System proxy nothing connects while the switch is on; hotspot
  guests go out only through the VPN (K37, HS8; q179). Under the block, a ping, an app update check or diagnostics gets «Kill switch is on. Connect first.»
  Subscription updates follow K3 «The question before an update goes round the kill switch» (SP54, SP55). Windows posts no notification: the tray's tooltip and menu carry the line (K49). Rejected: a standing line
  under the row, a toast or an OK-only notice instead of the dialog, a Windows notification when the block starts holding, a fifth tray icon.
  **Launch at sign-in beside it** (q157, q166): turning the kill switch on turns «Launch at sign-in» (K49) on with it, the dialog saying so in one sentence; turning
  that off while the switch is on is allowed and raises the F8 warning toast «Kill switch stays on after a restart» with «Show» over General (NS26, NP40); Show
  opens Settings › Connection and moves the focus to the switch's row — the focus ring, F19 focus, 2 inset (NS27, NP41), as K50's toast leads to its row. Rejected: F19
  found (two ways to point at a row), «Settings» or «Turn off» as the action, a lock on «Launch at sign-in», a dialog. The phone and the tablet have no toast:
  their kill switch is Android's. Frames are opt-in (`killSwitch` on `ConnectionTab`, the homes, K9, K5, K33's hero, K49's menu and tooltip); the Connection
  frames drawn before do not draw the row until they are next redrawn.
- **K15 Ping address panel (B-0421, DRAFT):** Advanced only, on the desktop and the phone; Standard draws no
  row, and the stored address stays in force. The row opens a panel of one value, as Download updates: the
  F12 drawer on the desktop (×, Esc, scrim; NP27–NP29), the F6 sheet without × on the phone (swipe, Back,
  scrim; icon `pulse`; NM37–NM39), titled «Ping address». The panel has no description: it is on the row.
  The body is K16 choice rows (radio and label; 40 with no gap in the drawer, 48 8 apart in the sheet), as
  the choices of Download updates: «Default» — the default address as its row's second line in code-s
  `muted-fg`, wrapping at its tokens and never cut, nothing at the row's end; «Custom» — under it, inset to the label (40), the F2
  address field in code: it wraps at its tokens, grows by lines of 20 and is never cut. The field's
  message line is reserved and empty; an address that does not read puts a `danger` ring on the field and
  the diagnostics' message «Only http and https addresses are supported» (`url.schemeUnsupported`) in
  `danger` in the message line. An address typed in Custom is kept while Default is chosen and comes back
  with Custom, as Custom in DNS Standard. The footer is an F1 secondary «Save» across the width (DRAFT): an
  address is typed, not picked, so — unlike Mode, Engine and Download updates — a choice does not apply at
  once; Save applies the choice and closes the panel. Save is disabled while Custom holds no address that
  reads. Closing without Save keeps the address in force; to return to the default, choose Default and
  Save. The row behind a panel with an address that does not read shows the address in force, not the
  typed one. The strings are drafts until the copywriter: «Ping address», «Also used to check the
  connection», «Default», «Custom», «Save»; in Russian the person chose «Адрес для пинга». On the phone's
  NM37–NM39 the page is scrolled so that the cut falls above TLS fingerprint and the Ping address row
  stands over the sheet.
- **K16 model and layout:** both depths edit one data set: the ordered list of rule groups (My rules — the
  default group, the user's own groups and each provider's group), each with its rules, Split tunneling,
  Geo files and DNS (K19); outside the groups, Catch All and FakeIp. Standard is a projection: what it
  cannot show (keyword, regexp, full, a provider's process rules) is not deleted but counted as the F1
  link «3 more rules in Advanced mode». **Where a group applies (B-0398):** a provider's group only on
  its provider's servers, and that does not change; a group of the user's own (and My rules) on all servers
  («All servers», the default) or on any set of server groups ticked with checkboxes: the user's own
  servers (My own servers) and any providers. A provider removed from the set leaves it; a set left empty
  means the group applies nowhere and says so in its head — it does not widen to all servers. Example: 1
  My rules on all, 2 Example VPN, 3 NotAVPN, 4 Work on My own servers and Example VPN servers — on a server
  of the user's own 1 and 4 are in force, on a NotAVPN server 1 and 3, on a Example VPN server 1, 2 and 4.
  Under Auto across providers only the groups for all servers. Each group's
  toggler is on/off. The first applying group wins (process rules too); DNS is the first applying group's
  that sets it. The list of groups does not depend on the server: what is in force for a server is the
  «See what applies to a server» view. The page is sections, not cards: an overline and rows; sections 24
  apart, 12 from the title to the rows, rows 8 apart on the phone and 0 on the desktop (rows 40, 48 with a
  second line); primary sections do not collapse, only a provider's list of rules does; in a row all controls
  share one height and one axis. Edits take hold by themselves: while connected the app reconnects a
  moment after the last one and says nothing; the × of an entry — the toast «Rule
  removed» (success, `accent-green`) with «Undo», no dialog.
- **K16 Standard:** toolbar: on desktop one 32 line — the F1 secondary «Add rule» at the left, Routing
  mode «All through VPN | Selected only» at the column's right edge (segments raised to the button's 32); on
  the phone «Add rule» across the width and, 8 under it, the segments across the width. A mode's list is the
  overline BYPASS VPN or THROUGH VPN, one line «No rules» when empty; BLOCK — the preset «Ads and trackers»
  with a toggler first, then the entries; PROVIDER RULES — a provider's group (a `surface` block, no ring,
  radius 8 on desktop and 12 on the phone) with its head row (chevron, name, the tag «Its servers only» — a
  draft, toggler; opened, its rules read-only in the same block), then the row «Priority: My rules |
  Provider rules». In Standard a provider's group applies only to its own servers, the user's rules to
  all; there is no «Applies to», and the set of servers ticked for a group of the user's own in Advanced
  does not act here. The last section is DNS
  SERVER (K19, `DnsStandard`): Standard has no Connection tab and DNS has no tab or screen of its own. An
  entry is a list row: 40 on desktop, 48 with a status, no gap between rows; padding 0 8 0 12, radius 8; no
  fill or ring at rest, hover `surface2`. A 24 column (`public`, the app's icon 24, a flag or a code on a 24×16
  plate, `lan`), the value in code-s and the tag in body-s `muted-fg` (Site, App, Country, IP address), the
  status («Downloading…» with a bar, «IP only», the reason an entry is not applied in `muted` with the row at
  0.4 — «Geo file missing», «Not supported on Android» (drafts), «Overrides Example VPN rule»), and × 12 in a
  32 slot. (The K16 card's text still gives the desktop's entry rows no block, `padding 0 8 0 12`, radius 8
  and hover `surface2`; its replica draws every list as an F19 block on the desktop too — see the report.) An app rule — in a Standard list and in a provider's rule lines — carries the app's icon in that 24
  column; in the Advanced table (`RuleRow`) a 16 icon stands on the value's first line, 8 before it (K21's phone row
  too). The icon is the installed app's own artwork, clipped to a circle, the same in every theme. Until
  it arrives, and for an app that has none or is not installed, the fallback: a `surface3` disc with a
  `border` ring and the App kind's `grid_view` in `muted-fg` — 16 in the 32, 12 in the 24, no glyph in the
  16 (`AppIcon({ name, size })` in `system/settings-shared.jsx`). The artwork on the pages is made-up stand-in,
  never a real logo. The rows of one list are one F19 block, on the desktop as on the phone (`EntryRows`, `BlockRows`,
  `StandardRouting`) — rows 48, 56 with a status on the phone, padding 0 12, `border`
  lines inset 12; the × 12 ends on the row's padding like a chevron; BLOCK holds the preset and the entries
  in one block; in PROVIDER RULES a provider's group stays a block of its own `surface` — it has its own
  content, and its toggler ends 12 from the block's edge like every other toggle of the column; Priority under
  them is a block of its own whose segments are a `surface2` plate with no ring. The label «Priority» and the
  segments share a line while both fit whole; when they do not (a long translation, a narrow column) the
  segments drop under the label, left-aligned, and the row grows: neither is cut (a K16 specimen shows it).
- **K16 Add rule wizard:** the F12 drawer on desktop, the F6 sheet without × on the phone, titled «Add
  rule». The step indicator is one 4 segment per step, gap 8, the steps reached `accent-green`, the rest
  `surface3` (two bars here, three in Diagnostics). Choice rows are 40 with no gap in the drawer and 48,
  8 apart, in the sheet. Step 1 — four choice rows: Site (`public`), App (`grid_view`), Country
  (`language`), IP address (`lan`); a tap goes to step 2, where ← returns. Step 2: Site — the label «Domain»
  over the F2 app-input (example.com), validation in its message line; a domain the opposite list
  holds warns «Moves from Through VPN» in the same line, Add stays available and moves it. App — the
  K18 body (search and rows with checkboxes, several can be ticked). Country — the F2 search and the
  countries as choice rows with a flag or a code, the device's region first, one picked, marked by the
  radio. IP address — the app-input «IP address or range». Pinned at the bottom: the segments «Bypass VPN |
  Block» (or «Through VPN | Block»), the main list's action by default; for App, Block is disabled with
  «Apps can't be blocked» under it; then the F1 secondary «Add» across the width («Add 2» with apps),
  disabled until the value is valid. After Add the container closes and the entry is in its list.
- **K16 choice rows** (`ChoiceRow`, `ChoiceList`): a row 48 on the phone and 40 on the desktop, padding 0
  12, radius 12, no ring and no fill; the F3 radio first, then an optional 24 lead (an icon, a flag), the
  label in row-title. The radio is what says the row is a choice to tap; it alone says which is picked —
  the selected row keeps the row's look, with no green fill, ring or label, so a choice does not shout
  louder than the setting it belongs to. A choice that cannot be taken is 0.4 and says why in body-s
  `muted-fg` at its end. An optional `description` — a body-s `muted-fg` second line under the label — makes
  the row `LIST_ROW_TALL` (56 on the phone, 48 on the desktop); it wraps rather than being cut (the Mode
  choice, K14). Rows 8 apart on the phone, 0 on the desktop; `grouped` — the rows of one F19 block, the
  block's lines between them (K19's DNS server choices).
- **FakeIp off and Catch All direct (K16, K21, proposal NM106, NP63).** Keep the muted description and the checkbox.
  Under them, across the row inside its 12 px insets, show `SettingWarning` (K15). The `warning` glyph is 12 in
  `warning-mark`, then a gap of 4 and «DNS leak: your internet provider will see the sites of the chosen apps»
  in body-s `warning-fg`. Let the text wrap beside the sign. Remove the warning as soon as either setting changes.
- **K16 Advanced, the groups column:** 256 between the page's 16 insets, a `border` line at the right. On top
  the settings outside the groups, as rows of the column with padding 0 12 (controls end where the groups'
  togglers end): Catch All 40 with direct | proxy; Enable FakeIp — the label, under it the description
  (it wraps, never cut), the checkbox. 12 under, a `border` 1px divider, 12 under that the groups: all the
  groups as one ordered list — the drag handle (`drag_indicator` 16 `muted-fg` in 24), the order number in
  code-s `muted-fg`, the name, on a second line where the group applies («All servers», «Example VPN
  servers», the ticked groups of servers separated by commas, or «No servers»; no rule count), the toggler; a row is 48, padding 0 12 0 4, radius 12, hover `surface`, selected
  `surface3` with no ring; the first group wins. Under the list, 8 apart, the F1 secondary «New group» (+),
  8 under it a body-s `muted-fg` line «The first group that applies wins»; «Process rules ignore order»
  under the list. 24 under that, at the bottom of the column, «See what applies to a server»: not a
  setting and not a list button, so it has its own look — the column's whole width, the control's height,
  radius 8, a 1px dashed `strong-muted` line with no fill (hover `surface`), the icon `visibility` 16 and
  label-s centred. Strings are drafts.
- **K16 Advanced, the group's content:** the content column inset 24, scrolling as a whole and shown from its
  top. The group's head — the name in the title role and ⋮ (F18, the menu at the column's right edge): a
  user's own group has Rename, Export, Delete (`danger`, opens F13); the default group and a provider's
  group only Export. Under the head of a provider's group, 4 down, a body-s `muted-fg` line «Changes are
  reset when the subscription updates» (draft): its rules and DNS are edited, a subscription update
  returns them; custom records in every group of your own. 8 under it the state of the provider's
  profile: a profile that came over an http subscription is not applied until Apply — a body-s
  `warning-fg` line «Routing profile not applied» (the http warning's tone, text only, no ring on the
  column) and 8 under it the F1 secondary «Apply»; after Apply both go. Entries the provider's profile left
  out are one body-s `muted-fg` line «3 entries left out»: alone if nothing waits, or 8 under Apply. Strings
  are drafts. There is no import into a group: import is New group from a file or by a link. Under the
  head, 40 rows with no gap: Applies to, Split tunneling ›, Geo files › and DNS › (`DisclosureRow`: icon
  16, row-title, the value in body `muted-fg` and the glyph 12 `muted-fg` at the end; hover `surface2`), then
  the Rules section. A row opens nothing under itself: its value stands in it on one line with an ellipsis, and
  its settings open in the F12 drawer on the desktop and the F6 sheet without × on the phone, one panel at a time
  (B-0438; K17, K19) — the page does not grow. What opens from a panel is a step of the same panel, not a
  second one.
- **K16 Applies to** (`vpn_lock`; every group, Advanced only): a provider's group — at the edge a locked
  field: the F2 field's box 32, the ring `border` (a step quieter than an editable field's), «Example VPN
  servers» in body `strong-muted` and `lock` 12 `muted-fg` at its end; no glyph, hover or focus — it does
  not open. A group of the user's own — the value in body `muted-fg` at the edge, «All servers» or the
  ticked groups of servers separated by commas, «No servers» for an empty set, and ›; a tap opens the panel
  «Applies to» (`vpn_lock`; `AppliesToDrawer`, `AppliesToSheet`): K16 choice rows «All servers» and «Selected
  servers», and under the label of the selected «Selected servers» the groups of servers as rows with the F3
  checkbox — My own servers, then each provider («Example VPN servers»). A choice applies at once and the panel
  stays open, so a set is ticked in one visit; closing keeps the set as it is; no footer. Any set may be
  ticked; an empty set does not mean all servers. A set left empty puts a body-s `warning-fg` line «Applies to no servers» in the
  group's head, 4 under the name. Strings are drafts.
- **K16 Export** (NM90–NM92, NP55–NP57). Export saves a JSON profile. Rules to servers, Auto and chains
  stay out. When some do and there is other content, neutral F13 with the warning glyph asks «Export without
  4 rules?», naming the count and explaining the omission. Cancel or Export. With nothing to save, just
  an F8 warning about the omitted rules, or «No rules» if empty. With no omissions, go straight to Save.
- **K16 Import from file** (NM88, NM96, NM89, NP53, NP54). Pick on the choice row. Keep an entered name,
  else suggest the file’s name or the first geo host. Preview under the row before Create, which stays pinned.
  A file holding only a record still gives a group (NM97, NP61). The summary shows Rules, record count,
  Applies to, Priority (last), geo and DNS addresses in full, Domain Strategy. A file
  can restore home DNS, resolver suffixes, custom records and local or http geo addresses. The group keeps
  its switch («The group will be off» when off). Restricted scope keeps only unique matches by provider name.
  Mark omissions at their setting, the record count, exceptional geo addresses and through-VPN resolvers
  that may bypass it in `warning-fg`, the latter under DNS bypassing VPN. Show the F5 bypass count, then
  records with all addresses, then rules in reject, direct, proxy order. Records and bypass rules take the
  warning ring. The first of repeated matchers wins. A duplicate name keeps the preview (NM94, NP59).
  A refused file keeps the previous choice under an F8 warning (NM95, NP60).
- **K16 New group, Delete, What applies:** New group — the F12 drawer on desktop, the F6 sheet without × on the
  phone, «New group»: «Name» and an app-input, the Rules label above choice rows Empty, Copy rules from
  another group, Import from file, Import from link. Copy rules from another group opens, under the row,
  the K14 select of the group to copy — any, a provider's too: the copy is once, on Create; the new
  group is the user's own, gets no provider updates, and where it applies is chosen by its Applies to (All
  servers by default). Import from link — an app-input for the address under the row. At the bottom the F1 secondary «Create»
  across the width, disabled without a name or the selected source. Delete — F13 `Delete "Work"?`, «Its rules are deleted with
  it.», Cancel and Delete. Strings are drafts. The «What applies» view (the F12 drawer on desktop, the F6
  sheet without × on the phone — it closes by swipe, back or the scrim), read-only: at the top the server as
  select-server-btn like the home's (a `surface2`
  fill on `surface`; Change on desktop, › on the phone), picked as on the home — provider, then server, with
  Auto across providers among the choices; by default the home's server. Under it, sections 24 apart:
  GROUPS — the groups in force in order (number, name, where it applies; a disabled group, another
  provider's group and a group of the user's own not ticked for the chosen server's group are not there); DNS — the servers and Domain
  Strategy in force, «From My rules» on the overline line; BLOCK, DIRECT, ROUTE TO, PROXY — in the order the
  core applies them (block > direct > the routes to a server, group or chain > proxy) — with a count on the
  overline line, a rule as a type chip in a 96 column, the value in code-s (wrapping), the group in body-s
  `muted-fg` at the end; in ROUTE TO, 4 under the value, across the value's and the group's columns,
  `arrow_forward` 12 `muted-fg` and the target as the rules table writes it (`RuleOutcome`): a server by its
  flag and name, a group `vpn_lock` 12 and «<Provider> Auto», a chain its servers one per 16 line with their
  numbers — the row grows by that line and by a line per further hop; a server a provider's `routes`
  names is a server; a rule an earlier group decides is not shown; the last line «Everything else → Proxy» — Catch
  All's outcome in the outbound's colour. Strings are drafts.
- **K16 Rules:** a section, not a card: a 32 line — the overline RULES, the F2 compact search at a fixed
  240, «Table | Text» raised to 32, every control 32 on the line's centre, no chevron (a primary section
  does not collapse). Under it, in the table, 8 apart, the F1 secondary «Add rule» across the column; 8 under
  it the filter chips, or with a selection (no Add rule) «3 selected» with Direct,
  Proxy, Block, Delete (each in its outbound's accent, Delete `danger`), compact 24, wrapping at the
  column's edge: the search gives them no width. A rule is a list row of 32, padding 8, radius 8: no fill or
  ring at rest, hover `surface2`; the F3 checkbox, the type and the value in code-s `fg`, the outcome in
  its outbound's accent; rows 4 apart so two checked rows stay two fills; a checked row is `surface3` with
  no ring, under the pointer too, the checkbox as it is. The value is not cut (F2, «Width and wrap»): it
  wraps at `/ . : ,` and the row grows by lines of 16, the checkbox, type, outcome and actions staying on
  the first line; an error under the row starts at the type column, its budget by the row's width past
  the checkbox, and is not cut; an invalid row has a `danger` ring; one the engine ignores is 0.4 with
  the note under it in `muted-fg`. The type chip — the parsed type as the field reads it — is 24, padding
  0 8, radius 8, code-s on `surface3` with no ring (on a selected row, which is `surface3` itself, it steps
  up to `border`). **Add rule and Edit rule on the desktop** (`RuleDrawer`; NP31, NP32): the F1 secondary «Add rule» with `add`
  across the whole column, 8 under the Rules line (with a selection it is not there: the action bar takes its
  place), opens the F12 drawer with the phone's form (`RuleForm`, K21; NM24–NM26), empty and titled «Add rule»;
  the pencil of a rule's row opens «Edit rule» with its values. Type — F1 secondaries 40 with one choice,
  wrapping, the chosen one picked green (`PICKED_TYPE`: `accent-bg-green`, 1px `accent-green` ring inset, label
  `accent-green`; the same under the pointer); the types domain, full, keyword, regexp, geosite, geoip, ip/cidr,
  app, process. Value — the F2 code field with its message line. Action — the outcome selector 32, with
  «server» the target 8 under it, a select box 40 across the column. Footer: Add — an F1 secondary across the
  width, disabled without a value; in Edit rule Delete (F1 danger) and Save side by side — Delete closes the
  drawer and removes the rule with the toast «Undo», no dialog. A tap on the target replaces the drawer's
  content with Route to and ←; Add and Save stay disabled until there is a target. The drawer closes after
  Add, Save and Delete. There is no always-open input row and no keycaps any more. Text: an F2-boxed editor in code 14/20 with a 32 gutter of line numbers
  in `muted-fg`; a line wraps at its tokens; an erroneous line turns its number `danger` behind a 2px
  `danger` mark and carries its message under it in body-s `danger`, across the text column's width and
  never cut; Cancel and Save follow, Save disabled while any error stands. Text does not show rules that
  route to a server and Save leaves them as they are: under the editor one body-s `muted-fg` line «3 rules
  that route to a server are in Table» (draft). Outbound selectors are 24 (32 beside a 32 field), padding
  0 8, label 14/20, radius 8; an unselected segment is tinted its outbound's accent-bg with `fg` text, the
  selected one filled with its accent and set in `bg`. **Keyboard focus** on a segment is the F1 ring, 2px
  `focus` (`strong-muted`) at offset 2, outside the segment and over its neighbours, with the 2px gap between ring and
  segment painted `bg` — so the ring is set apart from the filled selected segment and from the tinted one
  beside it. The colour is neutral, not `accent-blue-fg`: a blue ring on the selected direct, filled with the same blue, held only on the gap. The arrows move the selection from segment to segment, and the focus goes with it.
  Labels that do not fit: K14's «Segments that do not fit», with this switch's own column of numbers (#784).
- **K16 named outcome — a server, a group, a chain (B-0182):** besides reject, direct and proxy, a rule may name
  where its traffic goes: a server (a provider's or the user's own), a group — a provider's balancer, its
  Auto — or a chain of 2–3 servers, the last of which exits (B-0177). Auto across providers, groups inside a
  chain and a server twice are not allowed. `app:` and `process:` rules take no such outcome: app —
  direct | proxy, process — reject | direct | proxy. Advanced only: Standard does not show these rules and
  counts them in «N more rules in Advanced mode». **The outbound:** a fourth segment «server» (DRAFT) in
  proxy's colours — the traffic still goes through the VPN. Picked, 8 under the outcome stands
  the target: a K14 select box (`bg`, a `strong-muted` ring, `fg` under the pointer) across the column's
  width — the flag 16×12 and the name in body, a group `vpn_lock` 16 and «Example VPN Auto», a chain's
  servers joined by `arrow_forward` 12 `muted-fg`; names cut by an ellipsis (F7); at the end
  `arrow_forward_ios` 12 `muted-fg`. Empty, «Choose a server» in `muted-fg`, and Add is disabled.
  **In the table** the outcome in the RULE column is the target's name in
  `fg` with its glyph, as everywhere a target is named (K24, What applies); proxy's colour stays only on the
  selector's «server» segment: a server — flag and name in code-s; a group — `vpn_lock` 12 and «<Provider> Auto»; a chain — the servers one
  per 16 line, each after its number in code-s `muted-fg`, the row growing by a line per server past the
  first. A name in a provider's `routes` is a server of that provider with that name (several with
  one name — a group) and reads as a server; a chain of names reads as a chain. **No target** — the server deleted, the provider removed it, a
  chain's server gone, a server's key or address changed: the rule blocks what matched, not proxy and not
  direct, and the chain is not shortened. The row — a `danger` ring, `warning` 12 in the gone server's flag
  place, the name in `danger`, under the row a body-s `danger` reason: «Server not found, traffic blocked»,
  «Chain server not found, traffic blocked» (drafts); counted in Errors. A target the session's engine
  cannot build (Xray-Core chains only vless, vmess, ss, trojan) — the same. With AmneziaWG pinned no rule
  is applied: the row is 0.4 and «Not supported by AmneziaWG».
  **Route to** (DRAFT): a tap on the target opens the choice — the content of the F12 drawer on the desktop and
  of the F6 sheet on the phone, with ← (a step deeper; there is no second container). At the top the K14 segments «Server |
  Chain» across the width. Server — the home's choice (K10) without Auto across providers: a provider leads
  to its servers (K11, ← and the provider's name, no subscription summary), its Auto is a group; a tap on a
  row returns at once to the rule. **Chain:** the servers in order, 8 apart — the number in code-s
  `muted-fg` in a 12 column, the server as the home's select-server-btn on a `surface2` plate (Change on
  desktop, › on the phone; picked as on the home, servers only, one already taken 0.4), × an F1 ghost
  icon-btn, disabled while the chain holds only its two; an empty hop is the same plate with «Choose a
  server». Under them, while fewer than three, the F1 link «Add server» (`add`), a body-s `muted-fg` line
  «Traffic leaves through the last server». The footer — the F1 secondary «Done» across the width, disabled
  until two servers are set; Done returns to the rule with the chain. Strings are drafts.
  **Back from a changed chain** (proposal #1292, NM98, NP62, TV211) asks «Discard changes?» over the
  picker. Cancel keeps the hops, Discard returns to the unchanged rule. Closing the whole panel skips it.
- **K17 geo files:** a geodat is a header, the file's name in row-title at the left and, at the right
  edge, the refresh — an F1 ghost icon-btn `reset` (28 on the desktop, 32 on the phone) that turns into the
  loader (3 bars) while the file downloads; it has no card of its own. 8 under it the URL in the F2
  config field across the full width, wrapping over as many 20 lines as the address needs (32, 52, 72
  …) and never cut; the field has no message line, the status takes its place. Then the status line.
  The bar's 4 line is reserved in every state, so the status does not move when a download starts or
  ends. Statuses: not downloaded — «Not downloaded yet», body-s `muted-fg`; loaded — «Updated
  02.08.2026 14:01» with the size «32 MB» in code-s at the right; downloading — the bar (track
  `surface3`, fill `accent-green`), «Downloading…» and «12 MB / 32 MB» in code-s at the right; failed
  — the reason from `geo.refresh.*` in `danger`, one line («The geo database could not be
  downloaded»). **Built-in address:** no address was set — the user cleared the field of their group, or the
  provider's profile names none — so the file is fetched from the built-in address. The field is then empty
  and the built-in address stands in it as its placeholder — `muted-fg`, the same code 14/20, wrapped at
  its tokens like a value. A value in `fg` is an address somebody set; the placeholder is the fallback.
  Nothing else marks it: no caption, no tag — the placeholder is the mark. The status line and the refresh
  work as usual and fetch from the built-in address. Typing replaces the placeholder; a cleared field shows
  the built-in address again. An empty field is not an error: no message line, a `strong-muted` ring.
  **The row and its panel** (B-0438): on the desktop Geo files is a 40 row of the group's list beside Split
  tunneling, no gap, with the value in body `muted-fg` and › at the end — «Not downloaded yet» while either
  file is missing, otherwise «Updated» with the older of the two dates (`GEO_FILES_VALUE`), one line with an
  ellipsis. A tap opens the F12 drawer «Geo files» (NP8) with the geodat as described; on the phone Split
  tunneling and Geo files are rows of one F19 block, the value as the second line, and the F6 sheet without ×
  with `public` (NM43) opens. In the panel geoip stands over geosite 24 apart, each a header, a field and a
  status, with no card; there is no footer: the address is written when the field loses focus, and
  «Refresh» acts at once. The page under the row does not grow or move. Whether background downloads wait for Wi-Fi is an app-wide setting, not here: only on the phone,
  in CONNECTION (K15); the desktop downloads in the background on any network. Geo files is only in
  advanced and on the phone, not in simple. No card in a card: the content stands in the panel's body as it is.
- **K18 split tunneling:** the drawer title «Split tunneling» (F12 on desktop, body 504; F6 sheet on the
  phone, no footer). The rule type is direct / proxy (K16 segments, direct `accent-blue`); reject is not
  offered, VpnService cannot express it. The list caption is «Choose processes» on Windows and «Choose
  apps» on Android; the search is the F2 search «Search»; the desktop footer is the F1 link «Browse…»,
  centred. **Phone, Hide system apps** (`HideSystemAppsLine`; stated in the replica's comments, not in a
  K18 rule): the search block is the F2 search across the full width and, under it, left-aligned with the
  field's edge, the F3 checkbox «Hide system apps» at the control's height (gap 12, as between the body's other
  children), on by default and not remembered. On, the list holds the apps a person can launch; off, every
  package. The desktop has no such line. In the Add rule wizard's App step (Standard) only the search and the rows stand: the list is
  picked by the wizard's action; on Windows the same «Installed | Running» and «Use …» row stand there,
  and «Browse…» stands as the first row of the wizard's footer, 12 above its segments (the K16
  replica's `WizardFooter` draws none — a page contradiction). A
  row is 56 on the phone, 8 apart, and 48 in the drawer with no gap; padding 0 12, radius 8; no fill or
  ring at rest, hover `surface2`, pressed `surface3`; the app's icon 32 (`AppIcon`: its own icon in a circle, a
  `grid_view` stand-in without one), the name in row-title,
  the exe or package in code-s `muted-fg`, the F3 checkbox in a 32 slot. A site or an app lives in one
  list: an app of the opposite list grows its row by one body-s `warning-fg` line «Moves from Through
  VPN» (or «Moves from Bypass VPN»), and ticking it moves it; in the Site step the same
  warning stands in the field's message line.
- **K18 Windows: not only installed** (NP5, NP25, NP26; flow N steps 11, 54, 55). A process is picked
  three ways — from the list, by a typed name, or by a file. On the search's line stand the K14 segments
  «Installed | Running» (draft), raised to the line's 32 as «Table | Text» is on the rules toolbar; the
  search takes the rest of the width, at least 200. Installed is the installed apps (name and exe).
  Running is what runs now: each executable once, by name; a process whose path Windows does not give
  the app is not shown; the list is read again each time the tab is opened. A running process's row is
  the same app row: the exe's icon if Windows gives one, else the `AppIcon` stand-in; the name is the file
  description Windows gives, or with none the exe's name; the whole path as the second line in code-s
  `muted-fg`, one line, a long one cut at its start with «…» so the exe and its folder stay in view, the
  full path in the tooltip. The rule takes the exe's name (`process:curl.exe`), never the path. A typed
  name: the search offers what was typed as a process when the open list has no row for it — with no
  matches any file name («curl» is offered as curl.exe), beside matches only a name ending in .exe that no
  row has. The row «Use curl.exe» (draft) is the last in the list: a one-line list row (40 on the
  desktop), `add` 16 in the 32 icon column, the label in row-title, no checkbox; hover `surface2`,
  pressed `surface3`. A tap clears the search and the name stands first, checked (NP5). «Browse…» opens the system's
  open-file dialog filtered to programs (.exe); the chosen exe's name joins the list the same way — first,
  checked. The path is not stored; the dialog is the system's and is not drawn. A name the group holds
  that the open list has no row for stands first, checked, on both tabs: the stand-in and the name alone,
  a one-line row; unchecking removes the rule. The phone is unchanged: Android gives installed apps only,
  a package name is not typed and not picked from a file — no segments, no «Use …», no «Browse…».
- **K19 Standard:** there is no DNS tab or screen: in Standard the DNS server choice is the last section of
  Routing, «DNS SERVER» (overline and rows), under PROVIDER RULES and the link «N more rules in Advanced
  mode» — in the 656 column on desktop, on the Routing screen on the phone. Standard has no Connection
  tab, so the choice lives here. One F19 block of choices (`ChoiceList` `grouped`), rows of 48 on the phone and
  40 on the desktop, each with the F3 radio: Automatic, Provider (0.4 and «Not set by provider» when the provider sent no
  server), Cloudflare 1.1.1.1, Quad9 9.9.9.9, AdGuard 94.140.14.14, Google 8.8.8.8 (the address at the end
  of the row), Custom. Only Custom opens, 4 under its row, the F2 field; an address typed there is kept
  while another option is chosen and returns when Custom is chosen again. 4 under the field the formats
  line `IP[:port], https://, quic://, tls://, tcp://` — the field's message line, so on an error the
  `danger` message takes its place and the ring turns `danger` («Not a DNS server address», a draft
  string); 8 under, the engine tags «DoT: Mihomo only», «AmneziaWG: first server only» (24, padding 0 8,
  radius 8, `surface3`, body-s `strong-muted`). The server field (F2, «Width and wrap»): one server per
  line, a DoH address wraps at a token's edge, the field grows by lines of 20, nothing is cut. Own
  records are only in Advanced.
- **K19 Advanced, a group's DNS:** DNS is part of a routing group, not a tab of its own. In the right column of
  Routing it is a DNS row (icon `dns`) beside Split tunneling and Geo files. At its end, the value — the group's
  «DNS through VPN» servers, comma-separated, on one line with an ellipsis — and ›; a group with no DNS has no
  value (B-0438). A tap opens the panel «DNS» (icon `dns`; `DnsDrawer` — the F12 drawer on the desktop, the page
  stays and a scrim goes over it; `DnsSheet` — the F6 sheet without × on the phone): the label over the field
  (8), the settings 24 apart, one under another: DNS through VPN, DNS bypassing VPN, Domain
  Strategy (the K14 segments AsIs, IpIfNonMatch, IpOnDemand at 32 — across the panel's width on the phone —
  under them «Xray-Core only» and the warning «IpIfNonMatch and IpOnDemand can leak DNS»), and in every group of your own
  (including My rules) Custom DNS records. No footer: a field is written when it loses focus. There is no «Use
  provider DNS settings» switch (B-0314). Which DNS is used: the first enabled
  group, in order, that applies to the server and sets DNS; it is read in the «See what applies to a server»
  view (K16): the DNS section — the servers, Domain Strategy and «From <group>». The group's own DNS section
  has no «whose DNS» row and no dimming. FakeIp is a setting outside the groups: at the top of Routing's
  groups column with Catch All (K16), not here.
- **K19 records:** Custom DNS records are rows of records, a labelled setting of the panel (`DnsRecordsField`). A record: the F2 field of the domain and the
  icon-btn `delete_forever` on its first line (on the phone only in the Edit mode, see K19 phone); 4
  under it the F2 field of the addresses, one per line,
  ending where the domain's field does; both fields have their message lines. Records 8 apart with a
  1px `border` line between two, and at the bottom the F1 link with its icon «Add record» (a draft
  string). JSON comes and goes only through Export of a group and an import into a new group: there is no
  field with JSON. A record's error is a `danger` ring and the message in its own field's line («Not an IP
  address», a draft string). The page also draws a labelled comparison variant, “Variant” — records with no
  reserved message line (a line only on the field with an error, records 8 apart), on desktop and on the
  phone (the Edit mode too); it is a draft for comparison, not a rule.
- **K19 phone:** DNS is a row of the same F19 block as Split tunneling and Geo files, the servers in force as
  its second line and ›; a tap raises the F6 sheet without × «DNS» (icon `dns`) with all the fields — the two
  servers, Domain Strategy (the label, the K14 segments across the sheet's width, «Xray-Core only», the warning)
  and Custom DNS records. A record's two fields take the sheet's whole column, each
  with its message line; on the label line of Custom DNS records, at the right, the F1 secondary compact 32
  «Edit» (a draft string; `ListEditButton`). In its mode the domain's field has the `dense` ghost icon-btn ×
  (`close`) 24 with a 12 glyph in `muted-fg`, like the toast's ×, on its first line, 8 from it, centred in a 32
  slot (the 48 hit area stays), and both fields narrow to 294; the button reads «Done» and leaves the mode. ×
  removes the record at once, with no dialog: the F8 success toast «Record removed» (a draft string) with
  Undo, K16's `UndoToast`, 5s, over the screen, 16 under the status bar, 358 wide.
- **K19 provider group:** a provider's DNS is edited, like its rules — the same fields with their formats
  lines and tags; under the group's head the line «Changes are reset when the subscription updates» (K16)
  says that a subscription update returns the provider's values. A provider’s group has no record editor. A group created from a file is your own
  (NM93, NP58). On the phone Edit appears with the first record. A Domain Strategy locked because the engine is not Xray: the control 0.4
  and the note «Xray-Core only» in `warning-fg`.
- **K20 about:** one list, not a card per version: an F19 block (`surface`, no ring, radius 8 on the desktop and 12
  on the phone) of value rows (`SettingsGroupValueRow`), the page's 656 column on the desktop (at its left edge, as every
  settings tab) and the column on the phone, its rows Glitch, Core, Xray-Core, Mihomo divided by `border` lines. «Core» is the
  core's own version, its release tag (`CoreVersions.core`, e.g. `v0.2.17`; DRAFT for the copywriter): the first row
  among the engines, directly under Glitch, copied like the others; the name is short and the version
  one line of 16, no wrapping and no smaller size. The core reports an
  engine's version as its Go module version, a release (`v1.19.33`) or a build's pseudo-version
  (`v1.260327.1-0.20261021115930-1b1647cd9ddf`), with no spaces, so the version is the row's second line and
  never shares the name's: the name in label-s `muted-fg` on the label line with `copy` at its right end, an F1
  ghost icon-btn (28 on the desktop, 32 on the phone), and under it «1.0.1» in code-s `strong-muted`,
  wrapping at its tokens' edge over as many 16 lines as it needs and never cut or shortened; copy takes the
  whole string. A version the engine did not report reads «—» in `muted-fg` with no button; an older core
  that does not report its own tag has no Core row at all, no «—» (`WITHOUT_CORE`). Copying is
  confirmed by the icon itself, no F8 toast: `copy` turns into `check` `accent-green` for 1s, as the F1
  «copied» state. Simple and advanced are the same; the status bar on simple is as in SS1. On the phone the
  ABOUT section is this block and, 24 under it, the Support group (`AboutPhone`). The Support row is in Flow D.
- **K20 Open-source licences (B-0158, the texts are drafts):** the About tab's last block, 24 under the Receive from TV block (K38; in the drawn About tab and phone section it stands after Support, `AboutTab`, `AboutPhone`) — one F19
  link row «Open-source licences» with › 12 (40 on the desktop, 48 on the phone). It opens the list: the F12 drawer on
  the desktop (advanced as simple), the F6 sheet without × on the phone, the touch F12 drawer on the tablet in
  landscape (TB18), a screen under Settings on the TV (TV40). At the top the line «This app as a whole is licensed
  under GPL-3.0» (body-s `muted-fg`) and the F1 external link «Source code» (on the TV, the address
  `github.com/glitch-vpn/glitch` in code-s: a TV has no browser); below, the groups App, Core and engines,
  Fonts and icons, Flutter packages — an overline and an F19 block each, a row is the component's name and its
  licence as the second line, ›. Wintun is Windows only. No search. A row replaces the container's content with the
  licence's text (NS11, NM46, TV41): ← and the component's name as the title, paragraphs in body `strong-muted` 12
  apart, wrapping in full, never a field and never cut, the body scrolling; ← and the system back return to the list
  at the same place. On the TV the text is a block the D-pad holds, ↑↓ scrolling it, the back button «Licences». The
  list is long — the Flutter packages from the licence registry, a hundred rows and more: the sheet's body scrolls
  whole under the 36 fade, the header stands, a frame starts at a row (NM45).
- **K20 Telegram group (B-0687, approved 2026-12-09; NS23, NP38, NM61, TB36, TV165; flow N step 75):** the community's group, `https://t.me/glitch_vpn_client`: an F19 link row,
  `telegram`, «Telegram group», ↗ 12 (`arrow_outward`: the row leaves the app). A tap hands the address to the system, which opens Telegram or the browser, as «Source code» does;
  the app never opens a connection to it. 40 on the desktop, 48 on the phone and the tablet; simple and advanced are the same. It stands over «Open-source licences» in one block
  — the app's own links, About's last block: two link rows share one right edge (↗ and › 12), so one block is right here, where a button and a › were not. Rejected: a block of
  its own between Receive from TV and the licences; a row in the Support block; the top of About. The label is Telegram's own word; rejected: «Community» with Telegram on a second
  line, «Join us on Telegram», «Telegram channel» (a channel is read-only), the address as the row's value. TV: no browser is assumed, so nothing is handed to the system — after the
  versions a value row to read with no focus, «Telegram group» over `t.me/glitch_vpn_client` in `code-s` `strong-muted`, before the rows the D-pad walks; rejected: a row with › opening a
  screen with a QR code.
- **K21 screens:** in CONNECTION of the settings home, the connection settings are one F19 group (K15) and,
  24 under it, a second block: the Routing link row (icon 16, the label, › 12 `muted-fg` at the row's right
  inset, hover `surface2`) that opens a screen of its own. There is no DNS screen: DNS is part of Routing (in
  Standard the DNS SERVER section, in Advanced a group's DNS section, K19). A screen: the iOS status bar, a
  56 `surface` header — the F1 icon-btn `arrow_back_ios` and the title in the title role (Logs and
  Routing Inspector add `actions`) — and a body that scrolls with 16 insets; the bottom navigation
  stays, Settings active. Mode in INTERFACE (the Advanced settings switch of K43, NM52) sets the screen's depth and CONNECTION's rows: Standard — the sections of the
  desktop (K16, DNS SERVER from K19 last), Advanced — below.
- **K21 Advanced on the phone:** the two desktop columns one under the other: the settings outside the
  groups — an F19 block: Catch All 48, Enable FakeIp 56; all the groups in order (handle, number, where it
  applies, toggler; a long press drags), under them the F1 secondary «New group» across the width (the F6
  sheet), the line «The first group that applies wins» and 24 under it the dashed action «See what applies
  to a server» (the F6 sheet of the view, K16); all strings are drafts. The selected group's section: the
  head — the name in the title role and ⋮ (F18: an own group — Rename, Export, Delete; the default group's
  and a provider's — Export); under a provider group's head a body-s `muted-fg` line «Changes are reset when
  the subscription updates» and 8 under it the profile's state (K16: «Routing profile not applied» and
  Apply, «3 entries left out»); for an own group left with no server group, «Applies to no servers»
  body-s `warning-fg`; then one F19 block: Applies to (`vpn_lock`), Split tunneling › (the F6 sheet),
  Geo files ›, DNS › — each with its value as the second line and ›, each opening an F6 sheet without ×
  (Split tunneling's, `GeoFilesSheet`, `DnsSheet`; K17, K19: NM43, NM42, NM10). **Applies to** (K16, B-0398): a
  provider's group — a 48 row with a locked field 32 at the right («Example VPN servers» and `lock` 12); an own
  group — a 56 row: the label, as the second line the ticked groups of servers («All servers», comma
  separated, or «No servers»), ›; a tap raises the F6 sheet without × «Applies to» (icon `vpn_lock`,
  `AppliesToSheet`; NM41): K16 choice rows
  48, 8 apart: «All servers», «Selected servers» and, under the label of the selected
  one, the groups of servers as rows with the F3 checkbox — My own servers, then each provider; a choice
  applies at once and the sheet stays open; strings
  are drafts; then the RULES section with «Table | Text» on the overline's line. Table:
  under the overline the F1 secondary «Add rule» across the width, 12 under it the filter chips (All,
  Errors, Unsupported, with counts); rows 8 apart; no input row. A long press on any rule turns on the
  selection: that rule is checked, every row has a checkbox, and in place of Add rule and the filters
  «2 selected» and the F1 secondary compact «Cancel» on one line, under it Direct, Proxy, Block, Delete,
  wrapping at the column's edge; Cancel or unchecking the last row leaves the selection and hides the
  checkboxes. Text is the desktop's editor. Adding and editing is the F6 sheet without ×: «Add rule» opens an
  empty «Add rule», a tap on a rule opens «Edit rule» with its values. The form, 24 apart: Type —
  single-select wrapping F1 secondaries, height 40, the chosen type picked green (K16), gap 8 (domain, full, keyword, regexp, geosite, geoip, ip/cidr, app; process is not offered on Android),
  Value — the F2 field in code with a message line (a parse error in `danger`), Action — the outbound 32
  (reject, direct, proxy, server; app has direct and proxy, process has no server); with server, 8 under the
  outbound, the target 40 across the column — a select box with the flag and the server's name, a group's
  «Example VPN Auto» or a chain's servers, and ›; a tap replaces the sheet's content with the Route to choice
  with ← (K16); Add and Save are disabled until there is a target. Footer: Add — an F1 secondary across the
  width, disabled without a value; in Edit rule — Delete (F1 danger) and Save side by side; Delete removes
  with an Undo toast, no dialog. Strings are DRAFTS. Groups stay rows of their own; Applies to, Split tunneling, Geo
  files and DNS are rows of an F19 block; the rules in RULES are an editor with its own selection and
  errors, like the desktop table, not a settings group. Delete is the F13 dialog, New group the F6 sheet
  without × (K16). The Geo files sheet holds the two K17 geodat 24 apart, with no cards of
  their own. No card in a card.
- **K21 rule row (phone):** from 40, padding 4 12, radius 12, `surface2`, gap 8 — the type tag (the input
  row's type chip) in a 72 column, the value in code-s — for an app rule with the app's icon 16 on its first
  line, 8 before it — the outcome in code-s in its accent at the end; no
  ⋮ — a tap opens Edit rule. No checkboxes at rest; in the selection every row leads with the F3 checkbox,
  the checked rows `surface3` (a step above `surface2`) with no ring. The value is not cut (F2, «Width and
  wrap»): it wraps at a token's edge and the row grows by lines of 16, the tag and the outcome staying on
  the first line. A named outcome (K16, B-0182) is at the end of the row, no wider than 128, the target's
  name in `fg` with its glyph: the flag and the name in code-s, an ellipsis by F7; a group — `vpn_lock` 12 and «Example VPN Auto»; a chain —
  the servers one per 16 line with a `muted-fg` number, the row growing. No target — a `danger` ring,
  `warning` 12 and the name in `danger`, under the row a body-s `danger` reason from the value's column. An
  error is a `danger` ring and the reason under the row in body-s `danger` from the value's column; the
  budget is by that column's width and the error is not cut. A rule that does not reach the connection
  (Unsupported) has its content at 0.4 and, under the row from the value's column, a body-s `muted-fg`
  reason: «Not supported on Android» for a provider's process rule, «Geo file missing» for a geo rule with
  no file (drafts).

## First run, permissions, autostart, the window and tray, the app's own traffic (K44, K45, K49, K50, K51; flows O, G, W, R)

Cards in `design/cross-platform/cards/K44-first-run.jsx`, `K45-permissions.jsx`, `K49-tray.jsx`, `K50-own-traffic.jsx`, `K51-autostart.jsx` with their `.rules.md`; steps and frame labels in `flows/flow-O.js`, `flow-G.js`, `flow-W.js`, `flow-R.js`. This section is a digest of the rules; the pages win. The words on the frames are drafts until the copywriter.

**K44 · first run, flow O (approved 2026-12-03, B-0611; OM1–OM5, OS1–OS3, OB1–OB2, TV128).** At most three steps, each skippable, shown once — until Done on the last step or until the steps are skipped; closed in the middle, the next launch starts from the first (a server already added stands in Add servers as its own block). A launch through a provider's `glitch://` link confirms the link first (AM10, K7) and the steps start at Home style after Done (OM5). The steps: Add servers, Home style, Settings mode. No theme (it follows the system), no permissions: each is asked where it is needed (K45).
- A page is a screen of its own with no header, not a sheet over the empty Home. Phone: status bar on `bg`; a 56 row — ← from the second step, the K16 step indicator (`StepSegments`) between two 32 slots; the step centred in the 358 column; the action at the bottom, full width, 24 above the screen's edge. Title in display, centred, one body `muted-fg` line under it; the content is the column wide. Rejected: left alignment as in settings.
- One action: Add servers is Skip (secondary) until something is added, then Next (primary); Skip skips only this step and leads to Home style. Home style and Settings mode have a default chosen (Button, Standard), so Next keeps it; the last step is Done. Steps change by a 200 ms ease-out crossfade as K7's stepper (150 ms under Reduce motion).
- Add servers: the mascot at rest, not pressable (K3); F19 rows «Paste link or config» (K7 step 1, clipboard read) and «Scan QR code» (the F20 sheet, which reads a provider's code and another device's Share code, K29 — so no «from another device» row; the description says «From a provider or another device»). Added: a block above the rows with a glyph, the name, the server count and a green check. Home style: K43's thumbnails ×2 on the phone and tablet (88 × 176), ×1.75 on the desktop (140 × 98) in big tiles sharing the column, a body-s `muted-fg` line under each name; phone and tablet get Button and List, desktop also Table. Settings mode: the Advanced settings switch as two choices with radios in one F19 block, Standard by default.
- Shells: desktop — in the window under the header with no rail, a 560 column centred, the indicator at the top, Back at the left (from the second step) and the action at the right; no camera, so one row. Tablet — the phone's page in a 480 column at a finger's density. TV — one step, the K34 link screen already listening for the code, Skip at the end of the band finishes; the focus is on Other ways; no Home style or Settings mode there (the TV has one Home and no Advanced).

**K45 · permission screens, flow O steps 6–11.**
- **VPN disclosure** (approved 2026-12-03, B-0611; OM6, OM9, OB3, TV129; the words of OM6, OB3 and TV129 2026-12-22, #892): Google Play's rule for `VpnService` — a screen of its own, not together with other disclosures, with consent by an explicit action. Shown on the first press of Connect, before the `VpnService.prepare` dialog — phone, tablet, TV; the desktop has no such consent. It says only what is true of a client, not a provider (q87): traffic goes through the server the user chose, as the routing rules say; the app reports nothing about the user (no telemetry), and what the server sees is the provider's to decide; then «Android asks you to allow the connection next.». Look: `vpn_lock` 32 on a 56 plate of `accent-bg-blue`, a display title, one line, two facts as F19 rows (`route`, `shield_lock`), a body-s `muted-fg` line, Continue and Not now full width at the bottom. Continue is the only consent; Not now, Back and Home are not — back to Home, nothing asked, and the next Connect shows the disclosure again. After OK it is not shown again unless the VPN was revoked. TV: a screen opened from Home (K32's band), the focus on Continue. Rejected: an F6 sheet over Home (a store reviewer may not count it as a screen), one paragraph, «Cancel», a × in the corner. Fades in over 200 ms ease-out.
- **Notifications rationale** (approved 2026-12-04, B-0651; OM10–OM13, OB4): what the app notifies about — the tunnel's status and K46's notices; the line «Connection status, announcements and app updates.». Asked on the first Connected, on a screen of the same look as the disclosure (the notifications glyph on the plate, the title, the line, the status in miniature with the collapsed group of notices under it, a «what next» line, Continue and Not now); Continue is the Android 13+ request (OM11). After a refusal, once more at the first Connected of the next session, with the way out «Don't ask again» (OM12), after which the app does not ask. The row «VPN status» stays first in Settings › Connection (OM13): the value is what Android holds (On or Off), ↗ opens the app's notification settings. Not asked on TV (no shade) or before Android 13. The tablet is the same screen in a 480 column (OB4).
- **The disclosure at Kill switch's row** (approved 2026-12-22, #892; phone and tablet; OM21–OM24, flow O step 12): Android's VPN page lists only the apps that hold the consent, so with it missing the row shows the disclosure, then Android's dialog over Settings, then the page with Glitch in it; nothing connects. Connect's screen and words but for two: the line adds «Kill switch works only for apps allowed to use it.», the last line reads «Android asks you to allow the connection next, then its VPN settings open.». Not now, Back and Cancel return to Connection as it stood, no page, no toast. Another app set as always-on VPN: OM14's toast over Settings (OM24). With the consent held the row opens the page at once.
- **The VPN refused or taken** (approved 2026-12-09, B-0151; OM14, OM15, TV166): Cancel in Android's dialog shows nothing (the next Connect shows the disclosure again). Android refusing with no dialog — another app holds Always-on VPN and the system closes the consent before it is drawn, which the plugin reports as its own answer when the consent closes within a second — is a warning toast «Another app is set as always-on VPN» with «VPN settings» (OM14). Another VPN app connecting takes the tunnel (`onRevoke`): Home falls to Disconnected and a warning toast «Another VPN app took over the connection» says why once, with no action (OM15, TV166); in the background it waits for the next open.
- **Battery usage** (approved 2026-12-09; OM16–OM18, OB5): never at the first run or the first Connect; asked where there is a reason — Start automatically's rows (K51), and on the next open after the system stopped a tunnel that was up with no Disconnect, revoke or error: a warning toast «The system stopped the VPN in the background» with «Battery usage» (OM16). The action opens Android's exemption request while Optimized (OM17), the app's battery page while Restricted; Deny changes nothing and the toast comes again only after the next stop. The state stands at the head of Settings › Connection: VPN status, Battery usage (Unrestricted, Optimized or Restricted, `muted-fg`; `warning-fg` only while Start automatically needs it) with ↗ (OM18, OB5). Open for the person: the request dialog needs a restricted Play permission.
- **Xiaomi** (OM19, OM20): MIUI and HyperOS add their own Autostart (app op 10008) to the head (On, Off, or «Can't be checked»); its ↗ opens MIUI's list «Background autostart» (OM20, a proposal, #855), and App info only where the list does not open; the toast on an already Unrestricted Xiaomi opens App info.
- **Android TV** (TV129, TV166): the VPN consent alone; no battery request and no notification permission, no VPN settings page, so the toast takes no action. **When each is asked:** the first run — nothing; the first Connect — the disclosure, then Android's consent; Kill switch's row with the consent missing — the same two, then Android's VPN page; the first Connected — the rationale; the next open after a stop by the system — Battery usage; Start automatically on — K51's rows; Settings › Connection — the state of each, always, with ↗.

**K51 · autostart, flow G (approved 2026-12-07, B-0672; GM2, GM3, GB1 approved again 2026-12-10, B-0151; GM1–GM7, GB1, TV158–TV161).**
- «Start automatically» is its own F19 block in CONNECTION, 24 under the mode's block and above the connection block, at both depths (GM1, GB1); off by default; icon `power_settings_new`; one description on every device, «Starts with the device». It means a start by the system — the phone, tablet and TV turning on (on the phone and tablet after the first unlock, since the keystore opens only then; a TV at power-on), at Windows sign-in (K49's «Launch at sign-in»), and an in-app update counts as that start (q127). Always-on VPN (the Kill switch row) stays the system's path beside it; where both are on there is one start and no second tunnel. On TV a plain list row, the second after Connect on launch, OK toggles in place (TV158).
- **Connect on launch** (B-0474) stands above it in the same block, `play_arrow`, «Connects whenever the app starts», off, with no permissions. Start automatically alone: a start by the system brings the tunnel back if it was up. Connect on launch alone: it connects when the user opened the app. Both: they connect on every start, even if the VPN was off. Exceptions: no server chosen, the user disconnected in this session, the tunnel is already up.
- **What it needs** (q160, 2026-12-09): under the switch only **VPN access** (Allowed in `muted-fg` as a fact, no ↗; Not allowed in `warning-fg`, and a press on the whole row, ↗ 12, shows Connect's disclosure unchanged (K45; OM6, OB3, TV129, whose back button reads «Settings» here), then Android's dialog, then Settings with the row reading Allowed; approved 2026-12-22, #898), only while the switch is on, read on every return to the app. VPN status, Battery usage and on Xiaomi Autostart stand at the head of Settings › Connection always (K45) and turn `warning-fg` while the switch needs them; «Can't be checked» is `warning-fg` too. TV: VPN access only, the D-pad skips an allowed row; permission rows indented 28 (TV159). No chain of system screens when the switch turns on; no summary row.
- **The update window** (K47; GM4–GM7, TV160, TV161): on the Install step with the tunnel up, a line above the buttons — switch on and everything granted: «The VPN pauses during the install and reconnects by itself.»; otherwise «The VPN stops during the install. Open the app to reconnect.» with an F1 link carrying the setting's name (a `code-s` path line on TV). With no tunnel, both switches on and everything granted: «The VPN connects by itself after the install.»; otherwise no line. The link opens Settings › Connection with the switch's row in focus (GM6).
- Windows has the same setting as «Launch at sign-in» in General (K49): no permissions, no rows under it.

**K49 · the window and the tray on Windows, flow W (approved 2026-12-05, B-0147; WS1–WS4, WS6–WS8, NS22).** Settings › General: «Minimize to tray on close» (`download`, on by default) and «Launch at sign-in» (`power_settings_new`, off, B-0148) — F3 toggles, no descriptions, a block of their own after the app's look, before Announcements, the same in simple and advanced. With the first on, × hides the window and the VPN keeps running; off, × quits. Launch at sign-in opens the app in the tray with no window and does not connect on its own. Leaving (Quit, × with the switch off) always stops the tunnel. The first close with the switch on shows one Windows notification «Still running in the tray» / «Quit from the tray icon's menu.» (WS4), once per install. **Icon:** the app's mask at 16, a pair for a dark and a light bar picked from `SystemUsesLightTheme` — not connected an outline with the visor's full band, connecting `warning-mark` with three dots for the visor, connected four quarters (cream, blue, green, pink), error `danger-fg` with two crosses; the dark theme's bright tokens on both bars, inside a one-pixel dark edge on a light one; no badge, no motion (#797). A left click opens the window; a right click opens Windows' own menu (radius 8, padding 4, items 28 with a 32 check column, Segoe UI 12; no glyphs): the status in grey («Not connected», «Connecting to <server>…», «Connected to <server>», «Connection failed»), a divider, Connect or Disconnect, Show window, a divider, «Quit Glitch». In a proxy mode (#34) the menu and the tooltip read, while it runs, «Proxy 127.0.0.1:10808» and under it the server's bare name, never «Connected to» (WS7, WS8; approved 2026-12-22), and not connected «Proxy not running» (WS6). With the kill switch holding (K15), its line «Internet blocked by kill switch» is a greyed item under the status and the tooltip's third line, not connected or after an error. The tooltip is «Glitch» and the status line (WS3). Rejected: an F18 menu in a window of its own, a bold default item.

**K49 · the tunnel is gone with Kill switch off (proposal WS13, WS14).** While Windows retries, keep the amber
mask with three dots. The tooltip and the disabled menu line both read «VPN is off, connecting» in native colours.
Disconnect stops the attempts. See `shell.md` for the same state on Home.

**K50 · the app's own traffic, flow R (approved 2026-12-05, B-0460, q108–q116; RM1–RM5, RS1–RS4, RP1, TV148–TV151).** One setting for the whole of the app's own traffic — subscriptions, routing profiles, geo files, the daily release check, and the names of resolvers and servers — and the path it takes, direct or through a server. It replaces K15's «Download updates» (B-0315): the same row, sheet and drawer with a wider meaning; its frames NM17–NM22 and NP15–NP17 are replaced. Name «App's own traffic», icon `glitch_icon`, one description line «Subscriptions, geo files and server names» (the desktop's and TV's third line; the phone's sheet's first). The row stands at both depths: the phone last in CONNECTION; desktop simple a block of its own under the mode's; advanced the last row of the connection block; TV last in Connection. Choices: Standard and TV — Direct and Through a server; Advanced adds Through my proxy (K15's field; a TV does not type a proxy). Default: Through a server, on Auto; with neither a subscription nor a server it goes direct, since otherwise the first subscription could not be fetched. A choice applies at once, no footer; under the chosen one, indented to the label (40), what it holds (the server as the primary button with «Change», the proxy as an F2 field; the button opens K10/K11 in the same container). On Windows Direct is the physical network, outside the tunnel's routing. **The one exception, said once:** under Through a server, 8 below the button, one body-s `muted-fg` line «The server's own name is looked up through your DNS», with no fill, ring or glyph. **The toast** when the path does not answer: the traffic waits and does not fall back to Direct; an F8 warning «The server for the app's own traffic does not answer» with the action «Settings», once per episode, not when there is no network at all. «Settings» opens Settings at the row with the focus moved to it — the F19 focus ring, on every shell (RM5, RS4; q166; on the phone the ring shows though the last input was a touch and leaves with the next touch or scroll); the sheet and the drawer do not open on their own. Rejected: F19 found (accent-bg-blue fading), `surface3`, a yellow fill, a blink. TV: the value is the second line, the description the third, › at the end; OK opens the choice in place — Direct, or Through a server which opens the pools (an Auto of every provider and each provider's own Auto, no single servers), OK applies and returns; Back changes nothing.

