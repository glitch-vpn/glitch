# K42 · Home with Play — the rules under the card
Status: approved 2026-12-01 B-0605

## What it is, and when

- Another Home, for people who came from Happ and INCY (B-0605, the person, 2026-12-01): Play in the bottom bar, the state and the chosen server at the top of the page, the server list on the page itself. No mascot (and no K40 Orbit) and no button for choosing a server. It is turned on by a row in Settings › Interface (K14, LM10, LS3); off by default — the Home with the mascot stays the app's Home. Where to offer it the first time is the first-run stepper (B-0611).
- Approved 2026-12-01 (q54): way 1 — on the phone the provider is chosen in the head, through a sheet (q44, C); on the desktop the providers are a tree (q45, A); the search is as drawn (q49); the button is the Lens look in every state (q52); the phone's server row carries only the ★ (q43); the Settings row and the state at the top are as drawn.
- The shells: the phone is approved (LM1–LM11, LM14, LM15, LM20–LM25), desktop Standard (LS1–LS4, LS8–LS11) and the tablet in portrait (LB1, the full width after q57; the countries as a column — q60, 2026-12-01). The tablet in landscape already shows the list on Home (K36), and Advanced on the desktop shows the table (K12): there is no row there.
- The card is the app's alone, not an F5 variant in the UI kit: the extension has no bottom bar. If the person decides otherwise, the button moves into the F5 card and into its replica.

## The Play button

- The Play/Stop button — its states, the Lens look, the pointer, the press, the focus, disabled, the screen reader, and where it stands — lives in its own rules, K42-play-button.rules.md, and in their section of the card. Here: the bar, and the page around it.
- A tap on Stop while connecting cancels the attempt (the person, q53); the mascot's Connect does the same, and so does Orbit's. The behaviour is its own card, B-0610.

## Reduce motion, and what moves

- Nothing in the button moves, in any state and in any mode: connecting is a yellow contour and the glyph, with no loader, no spin and no pulse. Under Reduce motion (K40) Play is the same (LM11); the only thing that changes is the wordmark in the header — it stands still.
- On the page, only these move: the scroll under a finger, the pill's passage between tabs (F17), and the F1 loaders in Update and in a row's ping (Ping all's own button is the ring gauge while it runs, K8, whose arc turns and, in the mode, stands from the top and grows in steps) — they stay smooth inside the mode too, as K40 decided. The dots of «Collecting information» stand still in the mode (K9).
- When Ping all ends, the servers move to their new places, 300 ms on ease, in a list of 30 or fewer; a longer one, and any list in the mode, changes its order at once (K8 «The servers move to their places»; the person, 2026-12-27, #1285). The provider's head, the search, the countries' strip and Auto stay, and the page's scroll does not change.
  The countries' heads move with their servers, their tabs in the strip sideways and their rows in the desktop's and the tablet's column up and down, with them. The strip keeps the tab of the country in view in sight. The mark goes to the country now at the list's top.

## The bottom bar

- The F5 pill and Play, 12 apart, centred together, inside the phone's container of 120. Play stands on every tab: the row does not rebuild on the way between Home, Info and Settings (only the active item's width changes, as it does without Play), and a connection can be started from Settings after a setting has changed (LM10). Rejected: Play on Home only (the pill would jump by half a button between the tabs, or a hole would sit where the button had been).
- A narrow screen begins where the pill, the 12 and the button no longer fit between the margins of 16. The app measures the pill: its width is set by the language and by the font scale. In English at 100% the row needs 310, in Turkish («Ana sayfa») 336, in Russian 328: on a phone of 360 and wider the button floats only at a large font scale; on 320, in the long languages; at the largest type on a phone screen of 360 (≈ 300), always (LM9, LM25).
- On a narrow screen the pill stands centred on its own, and Play floats over the page at the right edge: 16 from the screen's edge and 16 above the pill's top (the person's sketch). It lands on the right end of the row beneath it — that row's ★ (LM9) — so the list ends with an inset of 120 + 72: the last row can be brought out from under the bar and the button. Rejected: a fixed break by width (360) — at a large font the row would not fit above it either, and in a short language the button would float for nothing; a button reduced to 48 beside the pill (under the pill's height, that is two heights in one row).
- Desktop Standard has no bottom bar — the navigation is in the rail. Play stands at the start of the status block, to the left of the two lines (LS1): the page's main control at the top, as Play sits in a playlist's header. Rejected: Play in the rail (the navigation items there are 40, square, with no words, and a circle of 56 does not fit a rail of 56); a floating Play at the bottom right (it would cover the ★ and the ping of the last rows — exactly where the pointer goes).

## The state at the top of the page

- Under the header, 12 above and 12 below, margins of 16: the K9 status line (body-s; Error in danger-fg; when connected, the session's time in code-s and in green, and on the right the traffic ↓ ↑ in code-s strong-muted) and, under it, the chosen server — a flag of 24 × 16 and the name in headline, one line with an ellipsis (F7). Under 340 the traffic leaves the status line — it would run into the margin; it is there in Info (LM25).
- Unlike K9, the name stands in every state, rest included: there is no button for choosing a server, and Play has to say what it will connect to. Under Auto, until the core names the node, a vpn_lock of 16 stands where the flag would, and the pool reads «Balancing across 30 servers».
- Where the status, the time and the traffic do not fit one line — a large text size — the traffic leaves first, at any width; then what does not fit goes onto a further line, at the left edge, 4 under, whole, as K27's time does. A status longer than the line wraps. Approved 2026-12-22, #909 (LM31). Rejected: an ellipsis on the status or the address — each is the one fact the line is for; a smaller size — it undoes the size the person chose.
- Approved 2026-12-27 (#1241): on the phone and the tablet in portrait the block is a band under the header: `surface`, the page's whole width, 72 high at
  the ordinary text size, with a 1 `border` line under it; the header keeps its own line, so the band reads as a row apart from the header's buttons
  too (LM1, LM3, LB1). On `bg` it read as the first line of the provider's block, which stands on `bg` right under it. The band adds no
  height. It has no hue: the state's colour is on Play and on the word. The desktop's block has Play at its left and stays on the page.
- Weighed against the band for #1241: B, a card on `surface`, radius 12, 16 from the edges — 24 higher, so the state stays pinned only from 684, and beside the search
  and the selected row it reads as one more thing to press (played beside the band in `design/explorations/1241-state-band.html`); a
  larger gap or a line alone — both blocks stay on one ground; a fill in the state's colour — a green or red band on a page whose Play already says it.
- What stays while the list scrolls: «What stays while the servers scroll».
- In a proxy mode the status line takes K9's words and the proxy's address as a link (LM27, LM30, LS13, LS14, #34, approved 2026-12-17); the phone's traffic gives its room to the address.
- While the port is not known — Android has started the app again and the session's record is not read yet — the status on every Home is the mode's word alone, «Proxy», with no address and never «Proxy Connected» (#34, approved 2026-12-22). The address comes into its place when it is read.
- In a proxy mode the live server's row says the mode's word, «Proxy» or «System proxy», in «Connected»'s place, the green
  dot as it is (#34, approved 2026-12-22): the phone (LM30), the desktop (LS14) and the tablet (TB38, TB39). The TV has
  the VPN alone (K15), so its row says «Connected». Rejected: the dot alone — a state told by colour only; «Running» — it reads as the server's own
  state.
- The kill switch holds traffic (K15, #1021: LM36–LM39, LS17–LS19, LB2, LB3): not connected or after an error,
  «Internet blocked by kill switch» stands on the status line, 16 after the state, as in the K5 details. That room is empty
  whenever nothing is connected (the phone's time and traffic have it while connected, the desktop's status line never fills it), so
  the server and the list stand still on every connect and disconnect. In German, the longest of the six, the line needs 304 of
  the 328 a phone of 360 has; where it does not fit — 320, a large text size — it goes under the state, at the left edge, 4 below,
  and wraps, never cut, as the time does (#909). The state keeps its word and its colour; a screen reader hears the state, then the
  line. In a proxy mode it stands after «Proxy not running» the same way.
- Beside the provider's geo files that did not come (K4, #1012) both stand, each in its own place: the kill switch in the status
  block, the files in the provider's head (LM38, LM39, LS18, LB3).
- With no servers there is still a line to say while the kill switch holds: the state and the kill switch's line stand alone at
  the block's place, over K3's empty state, with no Play and no server (LS19); otherwise a person whose first subscription cannot be
  fetched has no reason on the page.
- Rejected for the kill switch's line, played side by side in `design/explorations/1021-kill-switch-list-home.html`: a line of its own
  under the server — the list moves 20 on a phone and 12 on the desktop on every connect and disconnect, under a finger about to
  pick a server, and the reason stands apart from its state; the line in the state's place — «Not connected» and «Error» are gone,
  and only Play's colour tells a refused connect from a rest; a room of 20 kept for it always — an empty line for everyone
  whose kill switch is off. Not drawn, since K15 has rejected them on every Home: a warning card, and a link to the setting.
- Desktop: Play on the left, the session's time in the K4 band at the bottom, as in K9 on the desktop; the traffic is not written (it is in Info).
- With no servers there is no block: there is nothing to name; the K3 empty state stands in the centre (LM6). While the kill switch holds, its line stands there (below, LS19).
- Approved 2026-12-24, #1060: a subscription is in and has no servers — its head stands at the page's top and K3's state in the list's place (LM44, LS22). Where the state itself says that the kill switch holds the download (LS23), the status line over it is not drawn.

## The list on the phone

- On every layout with a pull gesture, pulling down does the same as Update in the head. It updates only the open
  subscription, even with no servers. On Auto it updates all subscriptions. My own servers and Favourites have no pull to refresh.
- The servers part of TV Home (K33), in a narrow column, with no shelf. It holds from 300 to 412.
- The provider is in the head (q44, C; LM1, LM14, LM15): the open provider's name, with a keyboard_arrow_down — one button, and a tap opens the F6 sheet «Choose a provider», with K10's choice rows (a radio, and meta under the name: the traffic, the expiry, ended); a tap on a row shows that provider on the page and closes the sheet. The name in the head runs to two lines; in the sheet it runs the full width: it is cut at no width and at no length. K10 decides which groups appear. If the open or focused group disappears, Auto takes its place and the keyboard focus. The order in the sheet is as on TV: Auto, Favourites, then the providers by last use. The price is two taps instead of one; a provider is changed rarely (the person). Rejected: K10 rows with a chevron (a chevron says the servers will open here, and here they open on the page) and with a ⋮ (it repeats the head's ⋮). The arrow in the head is the size of the system's chevron (12, as on a select and on a row that expands), not 16: at 16 it is larger than the glyphs of Update and Ping (the person, 2026-12-04).
- The head: the name (up to two lines), Update, Ping all and ⋮ — glyphs of 32, 16 apart, like the actions in the phone's header: two labelled buttons and a ⋮ would leave the name less than 60 at 358. The facts: the traffic and the expiry; «Updated at» at 358 would be cut — the loader in the button is what says an update is running; under 340 the expiry goes too. Under the head, 12 down, a search inside the provider («Search»).
- A provider's Auto sits under the search, as on TV and on the tablet; one row, with no line for the strategy (K39).
- A column of countries (200 on the tablet) would, at 358, leave the servers 142 — a server's name would get about 10 characters. So the column turns into a strip of tabs above the servers (CountryStrip): the flag and the country's name in body, at 32, 8 apart; the country in view is surface3 and fg, the rest are surface and strong-muted — the language of the TV's strip of names. A tap scrolls the list to that country, and scrolling moves the mark. This is the only departure from the parts of K33.
- A server's row on the phone is the K36 row without the pulse: 56, the flag, the name over the protocol, and the ★ — a ghost of 32 inside a zone of 48; one server's ping lives in the F18 menu of a long press, as in the K11 sheet (LM8; the person, q43: «the ★ only»). The name keeps 214 at 390, 184 at 360 and 124 at 300 (a long name takes an ellipsis).
- The open provider's geo files still coming, or not here: K4's note after the traffic, the dates giving way (LM32, LM33, LS15,
  LS16); narrower, the bar goes, then the traffic (LM34, LM35); in Auto's head and Favourites', led by the provider's name (LM40–LM43, LS20, LS21; K4 «Geo files of the provider», #1012).

## What stays while the servers scroll

- Approved 2026-12-27 (#1240), the person's rule: what stays follows the room left for servers. Three cases, from the free height — the window without the
  system's bars — at the ordinary text and interface size, for a provider with a strip of countries:
  from 660, the state and the provider's block (LM7, LM54); from 524 to 659, the provider's block alone (LM56); under 524, nothing.
  A phone of 360 × 780 is the first with either system bar, 360 × 640 the second, 320 × 568 and a short half of a split screen the third.
- Each number is what has to fit: the header 56, what stays, a country's heading 32, the servers — four rows, 248, or three, 184 — and 88 from the
  foot of the page to the top of the bottom bar. The state is 72, the provider's block 164: 56 + 72 + 164 + 32 + 248 + 88 = 660 and 56 + 164 + 32 + 184 + 88 = 524.
- The servers are counted under what would really stay: four under both, or else three under the block alone. Counted under both blocks
  every time, the middle case would be 64 high (596–659) and a phone of 360 × 640 would keep nothing.
- The app measures; the numbers are for the ordinary size. A larger text or interface grows the rows and the blocks, so 360 × 780 at text size 1.5 keeps
  the provider's block alone (LM59). A provider in one country has no strip: its block is 124, and both numbers are 40 lower.
- The provider's block is its head, the search and the countries' strip, 12 between them, on `bg`. Auto does not stay: it is a choice in the
  list, like a server, and it would cost a server's row (60) for a row pressed once; it goes up under the search, and the strip stops
  under the search in its place. Rejected: Auto pinned too — 720 and 584, which a phone of 360 × 780 with the system's three buttons (708) misses.
- The edge: a line of 1 `border` under the lowest thing that stays, as under the header, over the servers and not between them. It comes when the first row
  passes under and goes at the list's top. Where nothing stays, the header's own line is the edge. Rejected: the fade of 16 the strip had — under a block of
  164 it reads as a row half drawn, and it takes 16 of the room the count has just given to servers.
- At the top of the list the three cases are one picture (LM55 is LM14's page on a shorter phone): only a scroll tells them apart. The case is chosen anew when the room
  changes — a split screen, the text, the interface size or the language — and when another provider opens. A line that comes into a block by itself (a cause,
  the kill switch, an update that failed) changes the count only once the list is at its top, so nothing leaves or arrives under a finger.
- The keyboard does not count (LM60): the case stays as it was without it, so the field being typed into never leaves by itself. The bar is away while it is up. Where nothing
  stays, the page scrolls the field into view, as it does any field.
- With the state gone up (LM56) Play keeps its colour and sign in the bar, and the selected server's row says «Connected».
- A tap on a country brings its heading under what stays, not under the header.
- The tablet in portrait keeps everything, as before (LB1): the state, the head, the search and Auto stand, and the two columns scroll.

## Desktop Standard, and the tablet

- Desktop Standard, 744 × 730: the window's header and the rail as they are, the page at 16 from the rail, the header and the edge (K2); the K4 band at the bottom, as in Standard.
- The providers as a tree, in the left column (q45, A; LS1, LS4): a column of 176 holds a search across every server, and under it the providers; under an open one, its countries, one level in, like the folders of a mail client. A provider's row is a desktop list row of 40: the slot of 16 holds the disclosure (keyboard_arrow_down on the open one, arrow_forward_ios at 12 on a closed one) or the glyph of Auto and of Favourites, which have no countries; the name is row-title, fg on the open one and strong-muted on the rest; the choice's ✓ is at the end. A provider with no countries to show — no servers, or every server in one country; a server that names no country does not count — has no disclosure and lists nothing under it: the slot of 16 stays empty, so the names keep one line, and a press opens the provider and folds nothing (SpeedyVPN in LS1 and LS4). Rejected: the disclosure on every provider — it turned with nothing to show under it, and a screen reader said «expanded» of an empty branch. The countries are the rows of K33's column (32, 4 apart), the flag on the line of the providers' names, and the country in view is surface3. ↑ and ↓ run the whole column, → goes into the servers; the pointer is surface2. Every provider is in view, and one click away, and nothing grows across the page.
- The disclosure turns with the countries: a press on the open provider folds them away, and the next brings them back (the person, 2026-12-27; LS32, approved 2026-12-27, #1236): a tree closes by the press that opened it. Only the countries fold.
  The provider stays the one shown: its servers stand at the right where they were scrolled to, its name stays fg, its expander is arrow_forward_ios 12, and a choice made in it keeps its ✓ — as Auto and Favourites are shown,
  which have no countries. A press on another provider opens that one, countries and servers, and folds this. It stays folded while the list scrolls, a server is picked or the connection changes, until it is pressed
  or another provider is opened. A search folds the branch by itself and gives it back as it was. Enter and Space do what the press does. Rejected: closing the servers with it — the right side would stand empty; several providers open at once — the countries' marks would be of a list that is not shown.
- On the right, the parts of K33 at a pointer's density: a head with a ⋮, Auto with Update and Ping all beside it, and the servers; 464 is left for them. The pointer lights a row, as focus does on TV: surface2, and the ★ and the ping show (LS2); at rest, only a favourite's filled ★.
- The tablet in portrait, 800 × 1280 (LB1; approved 2026-12-01, q60), takes the full width, not the phone's column of 500 (the person, q57: «the margins on the left and the right are far too big»). The margins are the tablet's 24 (K36: portrait had no margins of its own, only the column), the page is 752, and the density is the touch of K36. From the top: the K42 status, a band across the screen with its lines in margins of 24 (#1241); the provider's head — the name with an arrow opens the providers' sheet, as on the phone (an F6 sheet up to 500, centred, like everything of the phone's in K36's portrait), every fact (the traffic, the expiry, «Updated at»), Update and Ping all as words, as in landscape, and the ⋮; then 12, and a search inside the provider; Auto at the full width; under it the countries in a column of 200 beside the servers at 536, as in landscape and on TV. The row is K36's row: the ★ and the pulse. The head, the search and Auto stay put, and the column and the list each scroll on their own, as in landscape; the rows run under the bar, with Play centred, as on the phone.
- Why a column, and not the phone's strip: at 752 a strip leaves a row the full width, and about 480 of empty space falls between the server's name and the ping — the eye loses the row; a column turns that width into a table of contents of the countries, in view, a country in one tap and with no strip to scroll, and the servers keep 536 — a phone and a half. The form is the same as in landscape and on TV: turning the tablet changes the shelf and the hero, not the list. Rejected: the phone's country strip above the servers, across the whole 752 (it was drawn for the comparison, and the person chose the column, q60) — for the reason above; the desktop's tree of providers (a column of 176 plus another column of countries leaves the servers about 340, and a provider in the head is already approved for a finger); a column of 500, centred — the person rejected it (q57).

## The row in Settings

- An F3 switch in Interface, after Reduce motion, on the phone, on the tablet and in Standard on the desktop (LM10, LS3); Advanced has no row — the server list is already the table there. The glyph is rows_view.
- The word is a stand-in; the copywriter will write it: «Server list on Home». It is not in lib/i18n. The row has no description (the person, q61): the title already says what changes; «Connect from the bottom bar» was rejected.
- Rejected: the segments «Mascot / List» (under Reduce motion the Home is not the mascot, it is Orbit, so the word would be wrong); a choice in a sheet (there are two values, and the switch already names them).
- A proposal, B-0618 (2026-12-02): the switch gives its place to the Home style setting (K43) — Button / List / Table as thumbnails, and List is this Home. The reason the segments were rejected has gone: Reduce motion no longer puts Orbit in the mascot's place (K40), and the button's look is chosen by its own row, Connect button. The frames LM10 and LS3 keep the old switch until the person approves K43.

## Search (q49)

- The person asked for a search of the servers: the TV Home the list is built from has none. The phone's sheets already search: K10 across every server, K11 inside one provider. The search is taken from there, an F2 search at its own sizes; there is no new component.
- The phone (LM14, LM20, LM21): under the provider's head, 12 down, an F2 search of 40, «Search in Example VPN», and only inside the open provider, as in K11. Searching the other providers from under the one head is wrong (the person): a field under a provider's name says that it searches in that provider.
- While the field holds text, Auto and the country strip give their place to the results — as in K11: a flat list of K11 rows (the flag, the name over the protocol, the ★), ordered by ping. Auto is not a match for the query, and a short list leaves the country strip nothing to span. Rejected: keeping the country strip above the results (tabs of countries, one or two of them in view, are noise above three rows); headings for the countries in the results (K11 does not set them; a row's flag names the country).
- A search across every server on the phone is K10's search, at the top of the providers' sheet (LM15, LM22), 12 above the rows, as in K10. While it holds text, the providers give their place to the results: headings for the countries (an overline and a count, K33) and rows whose second line is the provider's name, then the protocol, as in Favourites (K11, B-0646). A tap on a result chooses the server, shows its provider on the page and closes the sheet.
- The desktop (LS4, LS8, LS9): an F2 search of 32 at the top of the providers' column, 12 above the tree, across every server. Ctrl+F puts the caret there, and Esc clears it and brings back the open provider's servers. While the field holds text, the results take the place of the head and of the servers on the right — the same country headings and the same rows with a provider as in the phone's sheet; the open provider's branch of countries, in the tree, collapses: the results are not that provider's. A click on a provider in the tree clears the search and opens that provider. The pointer over a result shows the ★ and the ping, as in the list.
- The placeholder on the desktop is «Search all servers», not K10's «Search by name, protocol or country»: in a column of 176 that one would be cut at «protocol», and «all servers» says the thing the place does not show — that the field is not searching inside the open provider. Rejected: a wider column (the servers would lose width) and a field above both columns (it would split the tree off from the status, and it would speak of the page rather than of the providers).
- Nothing found (LM21, LS9): K3's title «No servers found», with no text and no button, in the middle of the results' place, as an empty provider on TV. Rejected on the phone: a button to search every provider, in the empty state — a second way into the sheet's search.
- The keyboard is down on the phone's frames (after Done): the pages do not draw the phone's keyboard. The words are drafts until the copywriter («Search all servers», «No servers found»); «Search in $provider» and «Search by name, protocol or country» are already in lib/i18n.

## Rejected at approval (q44–q54)

- Way 2, groups «as in Happ and INCY» (q46): a run of provider cards that collapse, and no country strip — in a long subscription there is no jump to a country, an open group pushes the ones below it down, and Home's form parts company with TV and with the tablet.
- The TV shelf on the phone, as it was first drawn: the screen's edge and the fade cut the tiles' names («SecureN…», «avourites»; the person, q42).
- A shelf of whole tiles (q44, A; it was LM12): a long name still takes an ellipsis, and the shelf holds the densest layer of the page.
- The providers' names as tabs that wrap, on the phone (q44, B; it was LM13): every subscription adds a line, and the page gets two strips of the one kind — the providers, and the countries.
- The name in the head opens an F18 menu on the desktop (q45, B; it was LS5): the providers sit behind a click, and with a mouse the list in view is the more convenient.
- The names as tabs that wrap, on the desktop (q45, C; it was LS6): the lines above the head grow with every subscription.
- The TV shelf on the desktop, as it was first drawn: scrolling sideways is a poor fit for a mouse and for a keyboard (the person, q42).
- The button's look A, Orbit (q52): bg inside the contour — at 56 a line of 2 px is thin, and rest, connected and error are told apart only by that line and by the glyph; Lens is read from its fill, at once.
- A third column, of providers, to the left of the countries' column on the desktop: the servers would keep about 300, and a server's name about 180; a shelf that turns its pages with arrows at the edges is that same sideways scroll, only with buttons.
