# Connection info, Logs and the Routing Inspector (flow I)

Part of the `glitch-design-system` skill; read `../SKILL.md` first. The pages win over this digest.

**Flow I — Connection info.** The destination of Info, the second item of the rail in advanced and of
the bottom navigation; simple's rail has no Info. Simple has no info screen of its own: connection
details are Details in the status bar, support is Settings › About › Support (flow D).

- **Advanced:** rail 56 with Info active, no status bar. Body 1124 (1180 − 56): the K22 strip 40, the K13 tabs
  «Logs | Routing Inspector» 40, the toolbar 48, then the table to the window's bottom, scrolling on
  its own. A click on a row opens the K25 details column at the right — an advanced inline panel like
  K5's details column, not a drawer: the table narrows to 780 beside the 344 column (a `border` line on
  its left, no scrim) and stays live and selectable. Steps 1 and 4 are not drawn separately: the strip
  is in every frame, and the inspector without a selection is IP3 without the column. IP3's inspector
  is on Mihomo, with the RULE column; IP6 is the inspector with the proxy tab. Share is the F12 drawer of K31
  over the page (IP4 — logs, IP5 — the inspector, app names hidden).
- **Mobile:** header 100; the Info screen is one scrolling page in the 358 column with the floating
  navigation, Info active: the K22 connection card and, 24 under it, an F19 block of two link rows «Logs»
  and «Routing Inspector» (›). Logs and Routing Inspector are their own screens with the ← header (K21);
  pause, Clear and Share are three F1 icon-btns 32 in that header, at the right edge, 8 apart
  (`ScreenHeader` `actions`, `PhoneStreamActions`). The Logs toolbar is two lines: the log level full
  width, under it the F2 compact search on a line of its own across the column; the inspector's has the outcome
  tabs across the full width, under them the search on a line of its own, without the level. Details are the F6 sheet without ×, by content up to 80 % (675). The phone
  inspector is shown on Xray-Core: no rule, the engine note instead; IM8 is the proxy tab. Share is the F6 sheet of K31
  without × over the Logs screen of a Mihomo session (IM6 — app names visible, IM7 — hidden).
- The inspector records only during a recording the person starts, five minutes, in the background too
  (`K24-inspector-recording.rules.md`); logs are switched off by the level Off. Share
  of logs and of the inspector opens K31 — the preview of what leaves, «Hide app names», Copy and Share;
  nothing leaves the device before Copy or Share. A copy is confirmed by the button itself (F1
  «copied»), no toast.

| step | name | frames |
|---|---|---|
| 1 | Connection info | IM1 (on advanced, the strip in every frame) |
| 2 | Logs | IP1, IM2 |
| 3 | Logs, record open | IP2, IM3 |
| 4 | Routing Inspector | IM4 (on advanced, IP3 without the column) |
| 5 | Routing Inspector, connection open | IP3, IM5 |
| 6 | Share, app names visible | IP4, IM6 |
| 7 | Share, app names hidden | IP5, IM7 |
| 8 | Routing Inspector, outcome filter | IP6, IM8 |
| 9 | Proxy mode, the address and the credentials | IP7, IM15 |

Step rules:

1. **Connection info.** The K22 strip, 40, under the window header across the body: flag, «Amsterdam 1» and
   «Netherlands», the session timer, «IPv4» and «IPv6» — each its own slot with a label-s `muted-fg`
   label before the value, the K8 protocol «vless xhttp», downloaded and uploaded with 12 icons, and at
   the right edge the status in label-s, «Connected» in `accent-green`. Slots 24 apart, no vertical
   lines or separator glyphs. On the phone the Info screen is the K22 connection card: the title
   «Connected» and «label — value» rows of 24 with no zebra; the card does not collapse; below it, 24
   apart, the F19 block of link rows «Logs» and «Routing Inspector» (›). Without a connection the values are «-», with no
   server selected «Server not selected»; an address the core did not report is the
   `connectionInfo.address` phrase under its label.
2. **Logs.** The «Logs» tab is active (K13). The toolbar is one 48 line, every control 32 on one axis:
   «Log level» and the K14 Segmented «Off | Errors | Info | Debug» (−1 / 0 / 1 / 2, Off by default),
   Info selected, green; the F2 compact search «Search logs», pause, Clear, Share. The K23 table: an
   overline head TIME, LEVEL, COMPONENT, MESSAGE; rows 32 in code-s with no zebra, the level in its
   colour — error `danger`, warning `accent-yellow`, info `accent-blue`, debug `strong-muted`; at Info
   there are no debug rows. The message on one line with an ellipsis. The frame starts at the top of
   the list, one row under the pointer.
3. **Logs, record open.** A click on a row marks it with the selected fill, `surface3`, no ring — the height does not change — and opens
   the K25 details column at the right, 344 wide, a `border` line on its left, no scrim: the table
   narrows to 780 and stays live. In the column a 32 header with the record's time and × (icon-btn);
   the fields Level and Component as 20 rows; the message in code 14/20 in full, wrapping, not in an
   input; the time is not repeated as a field. At the bottom «Copy JSON» — an F1 secondary compact
   with `copy`; after a copy the icon turns into `check` `accent-green` for 1s. × and Esc close the
   column. On the phone — the F6 sheet without × with the same fields and «Copy JSON» full width at the
   bottom.
4. **Routing Inspector.** The «Routing Inspector» tab: the inspector records only while a recording runs,
   started with Start recording and ended by Stop or after five minutes, so there is no memory warning. The
   toolbar has no log level: in its place the outcome tabs «All | direct | proxy | reject» (K24, All by
   default), then «Search hosts», the recording's status and button, Clear, Share. The K24 table: TIME, NET, HOST, SOURCE, INBOUND, OUTBOUND, RULE;
   rows 32 in code-s; the outbound is the core's tag in its K16 colour: proxy and proxy-2
   `accent-green`, direct `accent-blue`, block `accent-pink`; a connection that took a named server, group
   or chain — the name of the target in `fg` with its glyph, as in the Route to choice. The RULE column
   exists only while the engine reports the rule (Mihomo); on Xray-Core it is absent and HOST and SOURCE
   share its width. On the phone a 48 row in two lines: the host with its port over the time, the network
   and the outbound; the outcome tabs are a line of their own over the search.
5. **Routing Inspector, connection open.** A click on a connection opens the K25 column, on the phone
   the F6 sheet: the host in the header; Port, Network, Source, Inbound, Outbound in the outbound's
   colour or as the target's name with its glyph, Engine, Time, Rule. The frames show the connection to
   netflix.com that went to the server Amsterdam 1 Amsterdam 2. The core reports the rule only on Mihomo; on
   Xray-Core, in place of the value, one body-s `muted-fg` line «Not reported by Xray-Core». «Copy JSON» at
   the bottom.
6. **Share.** Share in the toolbar of Logs or the inspector (on the phone in the screen's header) opens
   K31: the F12 drawer «Share» over the Info page — the scrim over the strip, the tabs and the table, the
   rail outside it — and on the phone the F6 sheet without ×. On top an F19 row «Hide app names» (draft)
   with a toggler, off by default; 12 under it the preview — the F2 config editor field (K7), read-only:
   exactly the text that leaves, after RecordRedactor, a number at every record, a long record wrapping
   at its tokens. The field grows to the bottom of the drawer or to the sheet's limit 675 and scrolls
   inside after that, with a thin thumb. At the bottom two F1 secondaries of equal width, Copy and
   Share. Off — process and package names leave as on the screen: in a mihomo log in brackets after the
   source and in the ProcessName rule. The frames are a Mihomo session: the logs on Windows (IP4) and on
   Android (IM6).
7. **Share, names hidden.** The same container with «Hide app names» on: the preview changes at once —
   app names leave as `<app>`, `ProcessName(<app>)` and `[ProcessName <app>]`; addresses `<ip>`, the host
   of one's own server `<server>` and the rest RecordRedactor hides are hidden in either position. The
   frames: the Routing Inspector on Windows (IP5, Mihomo with the RULE column) and the same logs on
   Android (IM7).
8. **Routing Inspector, outcome filter.** An outcome tab in the toolbar leaves in the list the records of
   one outcome; the search works together with it. The frames select proxy: under it the tags proxy and
   proxy-2 and the connections that took a named server (netflix.com — Amsterdam 1 Amsterdam 2), group
   (www.twitch.tv — Example VPN Auto) and chain (bank.example.com, mail.example.org) — everything that leaves
   through a server; the target is written as everywhere, by name in `fg` with its glyph. direct is direct
   alone, reject is block and the rejected. The selected tab is K14's green, the words are not in the
   outcomes' colours: the colour stays with the records. A tab with no records is the table's head and under
   it the line «No connections» (K24). On the desktop it is Mihomo with the RULE column (IP6); on the phone
   the tabs are a line of their own across the column over the search (IM8).
9. **Proxy mode** (IP7, IM15; B-0030, K22, the rows are drafts). When the mode is not VPN (K15), Info shows the
   proxy's address as the same F1 link · code as under the mascot on Home (K9) and keeps no copy of the login and
   the password: the link opens the same panel — address, login, password and «Copy as URL» (the F12 drawer on the
   desktop, the F6 sheet on the phone; SS8, SM13). Advanced (IP7, System proxy): at the strip's right edge, in
   place of «Connected», a «Proxy» slot and the address, like IPv4; the table gives no height, the server's name
   gives width. Phone (IM15, Proxy; approved 2026-12-22, #34): the card's header reads «Proxy» in place of «Connected», in
   its green, and its first row is «Address» with the address; without a connection «Proxy not running» and «-». Rejected: a second strip and a section with the credentials (the first
   drawing) — the same secret in two places, and a password always on a screen that is shared to send logs.

K-card rules of the flow (from the cards in `design/cross-platform/cards/K22-connection-info.jsx` to
`K31-record-share.jsx`):

- **K22 strip:** across the 1124 body under the window header; 40 (the desktop's 32 grid), padding 0 24, slots 24 apart on one
  axis, a 1px `border` line under it. Flag 16×12, server name body-s `fg` and country body-s
  `muted-fg` 8 apart; `avg_time` 12 and the session time code-s; «IPv4» and «IPv6» each a slot, label
  label-s `muted-fg` 8 before the code-s value; the K8 protocol; `arrow_downward` 12 and downloaded,
  `arrow_upward` 12 and uploaded (icon and value 4 apart). Session values only while connected,
  otherwise «-» in `muted-fg`, as in K5. With no server selected the server slot says «Server not
  selected» in body-s `muted-fg` and the protocol slot is gone. The server's name is the strip's one growing
  slot: it takes all the strip's free width and the other slots keep their own; a long name ends in an
  ellipsis, shows whole in a tooltip on hover (`title`) and is copied whole.
- **K22 addresses and status:** the core reports each family separately (`onExternalIpChanged`). Until
  an address arrives its value is the `connectionInfo.address` phrase in body-s `muted-fg`: «Not
  reported yet», «Not available on this engine», «Off for this session», «Could not be checked»; the
  IPv4 / IPv6 label says whose phrase it is. Status is `connectionInfo.state`: Connected
  `accent-green`, Connecting and Disconnecting `accent-yellow`, Error `danger`, Disconnected
  `muted-fg`.
- **K22 phone card:** the K13 `SettingCard` (`surface` fill, no ring, radius 12, padding 12 — K22's own
  note says «surface, border», a page contradiction) with a 32 header
  — `mobiledata_arrows` and the status word in label in its colour. It does not collapse: it is the
  screen's main content. Under the header, 8 apart, rows of 24 with no fill and no zebra: the label
  label-s `muted-fg` at the left, the value at the right edge — names body-s `fg`, the country with
  its flag, the K8 protocol, addresses, traffic and time code-s. Provider, Server Name, Country,
  Protocol, IPv4, IPv6, Downloaded, Uploaded, Duration always; without a connection a session value
  reads «-» in `muted-fg`, as in the strip and K5. A balancer pool —
  «Balancing across 4 servers» (`connectionInfo.live.balancing`) in place of the server name, no
  country. No server selected — «Server not selected» body `muted-fg`.
- **K23 level and toolbar:** one 48 strip, padding 0 24, a `border` line under it; every control 32 on
  one axis, 12 apart: «Log level» label `muted-fg` and the K14 Segmented, the F2 compact search «Search
  logs» across the remaining width, icon-btn pause, F1 secondary «Clear» (32, the desktop's control height) with
  `delete_forever`, icon-btn `share`. Levels are `setLogsVerbosity`: Off −1 (the default: no logs),
  Errors 0, Info 1 (with warnings), Debug 2. The selected one is K14's green; the options have no
  colours of their own. There is no separate logs switch — Off is it. Pause holds the stream, its icon
  turns into `play_arrow`; Clear empties the list with no dialog; Share opens K31 — the preview of what
  leaves, «Hide app names», Copy and Share. The search narrows rows by component and message; it has no
  warning or error.
- **K23 table:** head 24, overline `muted-fg`, a `border` line under it: Time 88, Level 56, Component
  136, Message the rest; gap 24, padding 0 16 like the rows. On the TV there is no Component column (K35, TV32): the width is for the message, and the component leaves with «Send». The table is inset 8 from the edges so a
  selected row's ring does not touch the edge. Row 32, padding 0 16, radius 12, code-s, each value one
  line with an ellipsis: time `muted-fg`, the level as the core writes it, lower case, in its colour;
  component `strong-muted`, message `fg`. Rows stacked with no gap on `bg`, no zebra; hover `surface`;
  selected `surface3` with no ring, the height unchanged and the pointer leaving it as it is. The list scrolls under the head;
  nothing scrolls sideways.
- **K23 phone:** the Logs screen is its own, with the ← header (K21); pause, Clear (`delete_forever`)
  and Share are icon-btns 32, 8 apart, at the right edge of the header. The toolbar is two lines 12
  apart (padding 12 16): «Log level» and the level across the remaining width; under them the F2
  compact search on its own line across the column (F2, «Width and wrap»: at most one icon-btn beside a
  field). A `border` line under the toolbar; the list scrolls under it. Row 48, padding 8 12, radius 12,
  two code-s lines: time `muted-fg` and the level in its colour 8 apart, under them the message `fg` on
  one line with an ellipsis. The component and the whole message are in the details sheet (K25).
- **K24 inspector:** the core's inspector records only while a recording runs, one the person started
  with Start recording (`K24-inspector-recording.rules.md`). A recording lasts 5 minutes by the clock and
  runs in the background too, whether the screen is open or not; it ends by itself or at Stop, and what it
  caught stays to read, Share and, on the TV, Send. The Inspector lists routes, not connections. The buffer
  is the newest 2000 routes; a new recording appends to it, the oldest drop off when it is full, with no
  warning. Clear empties it and a running recording goes on. Order as in Logs: oldest at the top, the view
  follows the end and holds still under a scrolled-up person. No pause: Stop ends the recording, the scroll
  holds the reading. Disconnecting stops nothing.
  The toolbar is the logs' 48 strip without the level. In the level's place stand the outcome tabs
  «All | direct | proxy | reject» (below) and the F2 compact search «Search hosts»; Clear and Share stand
  where Logs' do, with no pause (Share opens K31). The recording status and button take the pause's place:
  desktop after the search, 12 apart; phone a line of 32 first in the toolbar, status at the left and the F1
  secondary compact button at the right; TV at the end of the tabs' line.
  The status is the dot (8, `danger`, breathing 1 to 0.35 over 1.6 s, still under reduced motion), 8, then
  «4:12 left» with the minutes and seconds in `code-s` `fg` and the word in `body-s` `strong-muted`; once
  stopped it is the count, `body-s` `muted-fg`, digits grouped by the locale («1,284 routes», «1 route»), and
  during a recording there is none. The button is Stop while it runs and Start recording otherwise. Before
  the first recording, and after Clear without one, the status is empty, Start recording stands in its place,
  and the tabs, the search, Clear and Share are disabled (0.4). Info's Routing Inspector row (phone) carries
  the dot and the time as a second line while a recording runs; nothing shows outside the app.
- **K24 outcome tabs** (`OutcomeFilter`, `OUTCOME_FILTERS`, `outcomeOf`): «All | direct | proxy | reject»
  leave in the list the records of one outcome; All by default, not remembered. K14's `Segmented` at 32 — the
  toolbar controls' height — with four tabs of one width, 72, at the start of the strip before the search; on
  the phone the tabs are a line of their own across the column over the search. No label before them: the
  words are those of the Outbound column. The filter and the search work together.
  The outcome words are as the engine writes them, lower case, and are not translated; «All» is the
  product's word, capitalised and translated, as the rules filter's «All» is. The reject tab is K16's outcome
  word, though Xray-Core writes the tag block.
  The colour is the log level's (K23): the selected tab K14's green (`accent-bg-green`, the word
  `accent-green`), the others `strong-muted`, the options have no colours of their own. It is the choice of
  what to show, not of an outbound: the colouring of K16's segments says «send traffic here», and All has no
  colour at all; the outcome's colour stays with the records under the tabs.
  Which tab a record falls under: block and a rejected connection — reject; direct — direct; whatever leaves
  through a server — proxy: the tags proxy and proxy-2 and a connection that took a named server, group or
  chain (the server outcome, K16); under proxy such a record is written as everywhere, by its target's name
  in `fg` with its glyph. The core's own plumbing (dns-out, exitecho) has no outcome: no tab but All shows it,
  and its outbound is `strong-muted`.
  Empty — no route falls under the tab or the search: the table's head stands and under it one line «No
  routes», body `muted-fg` on the rows' text inset (16; on the phone 12, a 48 row), no illustration. An empty
  buffer (no recording yet, or just cleared) reads «Nothing recorded» the same way — as K16's empty list «No
  rules» and K30's «No notifications» read.
- **K24 table:** overline head Time 88, Net 32, Host 152, Source 136, Inbound 64, Outbound 128, Rule the
  rest, at least 120: beside the details column (the table at 780) Host and Source give way to it, down to
  120 each; gap 8. Row 32, padding 0 16, radius 12, code-s on one line with an ellipsis: time and network
  `muted-fg`, host:port `strong-muted`, source and inbound `fg`, the outbound — the core's tag (proxy,
  proxy-2, direct, block) in its K16 colour: proxy `accent-green`, direct `accent-blue`, block and a
  rejected connection `accent-pink`; the rule `fg`. The Rule column exists only while the engine
  reports a rule — Mihomo. On Xray-Core it is absent, and Host and Source share its width (3 : 2).
  Hover `surface`, selected `surface3` with no ring, the height unchanged.
- **K24 named outbound:** a connection that took a named server, group or chain (a rule's «server»
  outcome, K16) is written as the target's name in `fg` with the glyph the Route to choice gives it — a
  server its flag 16×12 and name, a group `vpn_lock` 12 and «<Provider> Auto», a chain its servers by flag
  and name joined by `arrow_forward` 12 `muted-fg`, three as first → … → last (the middle one is in the K25
  details); the parts 4 apart, on one line with an ellipsis (F7). Never in the proxy, direct or block
  colours: the colour of an outbound says where traffic went at all, the name says where exactly.
- **K24 phone:** the Routing Inspector screen is its own, with the ← header (K21); pause, Clear and
  Share are icon-btns 32 in the header, as in Logs. The toolbar is two lines 12 apart, as Logs': the
  outcome tabs across the column, under them the F2 compact search on a line of its own across the column. Row 48, padding 8 12, radius 12, two code-s lines: host:port
  `fg` with an ellipsis, under it time and network `muted-fg` and the outbound in its colour or the
  target's name with its glyph, as in the table — slots 8 apart; the target's name gives way first.
- **K25 advanced column:** a click on a row selects it and opens the 344 column at the right — an
  advanced inline panel, like K5's details column, not a drawer: a 1px `border` line on its left, no
  fill, scrim or shadow. The table narrows to 780 and stays live: a click on another row changes the
  column's content. Padding 16, gap 12. Header 32: the record's name in code 14/20 `fg` with an
  ellipsis — a log's time, a connection's host — and the icon-btn × at the right; × and Esc close the
  column. Pinned at the bottom, the F1 secondary compact «Copy JSON» with `copy`: after a copy the icon
  turns into `check` `accent-green` for 1s, the label stays (F1 «copied»), no toast.
- **K25 fields:** rows of 20, 12 apart: the label label-s `muted-fg` in a 96 column, 8, the value in
  code 14/20 `fg` on one line. The level and the outbound in their colours (K23, K16); a named server,
  group or chain as its name in `fg` with its glyph, as in the K24 table — a chain whole, as in K16: the
  servers one per 20 line, each after its number in `muted-fg`, the Outbound label on the first line, so
  the server traffic leaves through is always seen. A log: Level,
  Component, Message. The time is the record's name in the header and is not repeated as a field. The
  message stands under its label, 4 apart, and wraps in full, with no input field. A connection: Port,
  Network, Source, Inbound, Outbound, Engine, Time, Rule. The core reports the rule only on Mihomo; on
  Xray-Core the value's place holds one body-s `muted-fg` line «Not reported by Xray-Core».
- **K25 phone:** the same fields in the F6 sheet without × (swipe, back, scrim): the title is the
  record's name in F6's title role, wrapping to 2 lines of 32 characters with no ellipsis (a host
  drops its brackets and port); by content up to 80 % (675). «Copy JSON» is the
  sheet's footer, an F1 secondary full width, with the same «copied».
- **K31 container:** Share in the toolbar of Logs (K23) and the Routing Inspector (K24) — on the phone in
  the header of their screens — opens this container, not the system Share at once: on desktop the F12
  drawer (×, Esc, scrim), on the phone the F6 sheet without × (swipe, back, scrim), by content up to 80 %
  (675). The title is «Share», as K29's. The body: the «Hide app names» row and, 12 under it, the
  preview; the footer: Copy and Share. Nothing leaves the device before Copy or Share; closing the
  container hands nothing over. The footer is two F1 secondaries of equal width, 12 apart: Copy (`copy`)
  at the left, Share (`share`) at the right. Copy confirms itself (F1 «copied»: `copy` turns into `check`
  `accent-green` for 1s, the label stays), no toast. Share hands the preview's text to the system Share.
  Both take exactly the text of the preview.
- **K31 what a TV sent (K38):** the same container opens for logs and connections that came from a TV: the
  title names what came — «Logs» or «Connections» in place of «Share» (the phone sheet takes an icon,
  `clarify` and `category_search`) — and the lines naming the TV, «From Mi TV Stick» and under it the TV's address
  (K38), stand in the switch's
  place: the TV set «Hide app names» before it sent, so the row is not offered again.
- **K31 preview:** the F2 config editor field, the same as in K7's add step (AS2): exactly the text that
  leaves, already after RecordRedactor and in the form the switch sets. Read-only: the filled look
  (a `strong-muted` ring), no caret and no message line; the text can be selected. A number at every
  record: logs — a line a record (the time in UTC, the level, the component, the message — `shareText`),
  the inspector — a line a connection (the time, status, engine, network, host:port, inbound, the
  outbound as the core's tag, the rule in brackets; no source — `connectionsShareText`). A long record
  wraps at its tokens and gets no new number. The editor colours only INI, YAML and JSON: log and
  connection lines have no highlighting. It grows with its text until the container reaches its limit —
  the sheet 675, the drawer the bottom of the window — then scrolls inside, vertically only, with a
  thin thumb; the switch row and the buttons stay in place. The field does not give way below three
  lines — then the container's body scrolls.
- **K31 Hide app names:** an F19 row: `visibility_off`, the label in row-title, the F3 toggler; a press
  anywhere on the row toggles it, hover `surface2`. Off every time the container opens and not kept
  between shares. The label is a DRAFT for the copywriter. Off — app and process names leave as on the
  screen: an Android package and a Windows exe in brackets after the source in a mihomo log and in the
  ProcessName rule. On — they leave as `<app>`. The preview changes at once. The rest of RecordRedactor
  acts in either position: addresses `<ip>`, the hosts of one's own servers `<server>`, the names of
  servers from links `<proxy>`, keys and tokens `<redacted>`, links down to the scheme, host and port;
  a connection has no source.
