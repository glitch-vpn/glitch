# K33 · Android TV Home — the rules under the card: the page, the tiles, the list

## Home, one page

- On the left, the hero: logo and navigation (K32), mascot D 140, and under it what it will connect or has
  connected: the status (K9's words, the timer in green while connected), the server name in headline with a
  flag (a long one runs while the D-pad is on the mascot, K32), the provider (vpn_lock 12 before it when Auto
  chose the server, as select-server-btn writes it), the traffic. In the hero only the mascot presses. No
  «Change» button: the choice is made on the right, on the same page.
- On the right, from the top of the safe area, the shelf and under it the open tile: the head and its servers
  — at rest, Auto and two servers whole. No empty half: the right is always a list. Focus on open is on the
  mascot; ↓ from the mascot to the server in force (the open tile's selected row), → to the shelf.
- Rejected: a choice screen of its own — an extra press and a Back; a bento of tiles in mixed sizes —
  providers have no pictures, and a large tile adds nothing to the name and the ping; tiles for servers — ★
  and ping in a tile are harder for the D-pad than in a row, and 300 servers as tiles scroll in two axes.

## Tiles

- The shelf is providers as a channel app's categories: Auto across every provider, Favourites, providers by
  last use, «+» at the end (Add configuration, K34). Tile 172 × 72, a card: surface fill, radius 12, padding
  12 on the sides and 8 top and bottom; the name in row-title (built-in names Auto, Favourites and My own
  servers do not run), under it K10's meta in K4's colour (one line or two: Near a subscription's end) and the
  best ping at the right. The shelf runs off the screen into a fade: a clipped tile shows there is more; a
  thumb under the shelf (see Many subscriptions).
- The tile the D-pad stands on opens its servers below at once, no OK: the shelf is the list's tabs. ←→ along
  the shelf, ↓ into the list (the row in force, else the first), OK = ↓. States: rest, surface; focus,
  surface2, the ring flush and growth to 1.04 (K32); open (focus has left into its list), surface3; the
  provider of the choice in force — check 16 at the end of the name.
- Auto across every provider opens one Auto row and nothing under it (#735).
  Favourites is a flat list of every provider's favourites, the provider on the second line, then the K8
  protocol (K11, B-0646; the provider yields), no country column; Favourites has Auto over its servers, with
  Ping all at the right (TV14, TV81). While that Auto is chosen, the Favourites tile has a check, as the
  provider of the choice in force does; the same while a server chosen in the favourites list is the
  selection: the choice remembers where it was made, and the check does not move to that server's provider
  tile (the person's decision, 2026-11-17: highlighting what the person did not choose is bad UX; flow S,
  step 22). Group visibility follows K10. The open list keeps an unstarred row in reach of the remote until
  another tile opens. If the open or focused group disappears, Auto takes its place and the focus.

## Near a subscription's end (approved 2026-12-27 #1237: TV208, TB57, TB8)

- The tile says the end in the words every other place uses, «Expires in 22 minutes», «Истекает через 22 минуты», in the
  traffic's place and in K10's colour. In Russian that is 148 wide; a tile with a ping holds 102 on the TV and 82 on the
  tablet, so the tile takes two lines.
- One line while the whole of it fits beside the ping, or in the tile where there is no ping. Otherwise two: the break
  is at the line's last ordinary space, before the number, which a no-break space holds to its unit («Истекает через»,
  «22 минуты»; in German «ab» is held too). The first line has the tile's whole width, the second stands beside the ping,
  on its line. Auto's caption goes by the same rule; any other meta keeps one line and an ellipsis.
- The box is 72 with or without the second line: 8, the name 20, 4, two lines of 16, 8. A count that begins, or passes
  from days to hours, moves nothing on the shelf. The tablet's tile takes the TV's 8 above and below; its 12 left 48
  for the 52.
- At a larger text size every tile grows both ways, the insets as they are: the TV's 24 + 148 × the size wide, the
  tablet's 24 + 128 ×, both 20 + 52 × high. The words break where they do at the ordinary size.
- In the open tile's head the count stands in the date's place, in the tile's colour, on one line; on the TV it leaves
  no room for the time of the update, which goes whole.
- Rejected: a tile as wide as its line — 218 in place of the tablet's 152, and the row moves by itself when
  the count begins and at each change of unit, under a finger or the D-pad; the ping gone while the tile counts — the
  number the provider is chosen by goes from the one tile, and on the tablet the longest lines still take two; shorter
  words on the tile alone — the end was to read the same everywhere; the ping up on the name's line — it takes 46 of the
  name. All three to play with: `design/explorations/1237-tile-deadline.html`.

## Many subscriptions (TV34, TV35)

- Chosen: one shelf of full-size tiles, however many. Past the key line — a tile and a half from the left
  edge — focus stays and the row moves under it: the eye does not chase the ring, and a clipped tile shows
  on both sides of the focus; at the ends the row stops and focus reaches the edge. On the right, tiles run
  past the safe area to the screen edge; on the left a clipped tile fades out. Under the shelf, a thumb — a
  thin F2 thumb on its side: 4, divider, on a surface2 track the width of the column: shelf length and the
  view's place in it, at once, no words and no translation. Drawn only when the shelf is longer than the
  column.
- Fast: last-use order keeps what is needed in front — the provider of the choice in force is the third
  tile, one long unused is at the end. Holding → runs the row on the remote's repeat, and the servers under
  the shelf wait until the D-pad has stood 300 ms: a tile passed over opens nothing and loads nothing. The
  row remembers its place: focus leaves into the list or onto the mascot — the shelf stays (TV17).
- A long name: on a tile, one line with an ellipsis (F7), and in focus it runs (K32, A long name); in full,
  in the head under the shelf, across the width, up to two lines; an ellipsis only past the second (TV35).
- Rejected: a second row of tiles — the list loses 84 of height (at rest, Auto and one server under the head
  instead of two), and ↓ from the first row lands in the second, not the servers; small tiles with only a
  name — K10's meta goes («traffic ended», the term), which is what sets a tile apart, a long name has less
  room, and 4 visible instead of 3 among ten subscriptions decides nothing; a «More» tile — a rare provider
  hides behind a screen and Back, though use order already keeps frequent ones in front; a «4 of 10» counter
  — words and digits to read and to translate; the thumb says the same at once.

## Head, row, favourite and ping

- The open tile's head takes the full width: the name in title, facts under it in slots 24 apart, no
  dividers. Under the head, a one-line Auto and, to its right, separate F1 icon-btns for Update and Ping all
  (TV81–TV83). A shared pool's action is «Update all»; Favourites and one's own servers have only «Ping
  all». An empty subscription shows Update over the empty state (TV17). While loading, the indicator takes
  the icon's place and the focus ring stays on the button (TV15).
- A server row is a K11 row of 48: flag, name over the K8 protocol, two F1 ghost icon-btns — ★ for favourite
  and pulse for this server's ping (B-0471, B-0472) — and the ping at the row's end, the list's right edge
  (B-0565, the rule A list without focus). At rest the slots are empty; only a favourite shows ★ in fg; the
  row under the D-pad shows both buttons in fg. The ★ glyph is the state: not a favourite, outline
  star_outline; a favourite, a filled star; colour does not carry it. → from the row onto ★, → again onto
  ping; OK on the row chooses the server (tunnel up — reconnects), OK on ★ toggles the favourite at once, no
  toast; OK on ping — a loader in the button, and the number in the ping slot updates.
- Outline against fill, not colour: from three metres the same star in muted-fg cannot be told from an
  inactive button, and outline against fill reads with no colour (the person's decision; star_outline in the
  font beside star). OK on ★ swaps outline for fill and back, at once.
- The provider's geo files still coming, or not here (#1012): K4's note in the dates' place, after the traffic (TV184,
  TV185), and in Auto's head or Favourites' after the number of servers, led by the provider's name (TV187, TV188). It takes no
  focus and moves nothing; Update, → from Auto, fetches them again; Favourites has none, and the provider's own tile does. The rest
  (TV186) included: K4 «Geo files of the provider».

## A list without focus, and the end (B-0565, B-0564; the person's review, 2026-11-24)

- It was: when the D-pad left the servers (mascot, navigation, shelf, head, Auto or a country), the country
  column unfolded and the rows narrowed on the left, and every row kept two empty button slots on the right,
  ★ and ping — 72 empty at the list's edge, under Auto and Ping all. It read as a hole, as if the list were
  cut (the person: "a hole shows at the right edge of the server list").
- Chosen: on TV the ping stands at the end of the row, at the right edge, in every state, and the ★ and ping
  buttons stand before it; the rows' pings and the right edge of the pool's buttons hold the list's edge.
  While the list holds the D-pad (a row, its ★ or ping, the row's menu), every row has both button slots:
  the ★s in one column as the D-pad moves down the rows, both buttons on the focused row. While it does not,
  the ping button's slot goes, the ★ slot stays (a filled ★ on a favourite), and names take the width (TV73,
  TV74).
- One reflow for the whole list, with the country column folding, on its curve (200 ms; under reduced motion,
  a snap), and the pings do not move: only the left of the row and a favourite's ★ move, by one slot. The
  country column, as before, stays open when focus is not in the servers — countries at rest are read by
  name. The tablet (K36) is unchanged: its buttons are always there, no empty slot, and the ping stays in
  front of them.
- Rejected: the old order ping, ★, ping button, with one ★ slot at rest — rows that are not favourites are
  still empty 36 at the edge, the same hole, smaller; buttons only on the focused row, no slots on the rest
  — the focused row's ping would jump by the buttons' width at every D-pad step; leaving the country column
  folded when focus leaves — that does not close the hole, and countries at rest lose their names; the order
  ★, ping, ping button — the ping button is pulled off the number it updates.
- End of the list: a bottom fade says more rows are below, so it stands only while they are, and fades
  (opacity 150 ms, as an F14 scrim; under reduced motion, at once) when the last row enters the view, and
  returns when the list leaves the end. Above the end the focused row is held 36 clear of the fade; at the
  end the last row sits on the area's bottom edge, FOCUS_ROOM under it, the ring whole (TV75). A list that
  fits has no fade.
- Rejected for the end: empty space the height of the fade after the last row, for the list to scroll into —
  the fade would sit on nothing and say more below, and every list would lose a row at its end; a shorter
  fade near the end — the focused row would still sit under the veil.

## A long list, chosen and connected

- A subscription of hundreds of servers is split by country; countries and servers, by best ping. Left of
  the servers, a country column: flag and name — readable from the couch (ISO codes are not). ↑↓ on the
  column scroll the list to that country at once, → enters it on the first server, ← from the list returns
  to the country in view. The country in view is surface3, its name fg; the rest strong-muted. In the list a
  country has a quiet head (overline and count), not focusable; the head of the country in view stays at the
  top while its rows move under it. CH± is the next country. A provider in one country has no column.
- A provider's Auto (the person's review: "Auto for the whole provider is gone"). Chosen: the Auto row is
  pinned under the head, above the country column and the servers, and does not scroll with the list. Auto
  is one row with a ping (K39). D-pad: ↓ from the shelf is Auto; ←→ between Auto and the buttons; ↓ enters
  the list; ↑ from the top of the list returns to Auto. ↑ from Auto or a button returns focus to the open
  tile. No Auto per country: the model has no such pool (K10–K12, one Auto per provider), a country's best
  server is already its first row (the list is by ping), and an Auto in every country is an extra D-pad stop
  per country and a pool per country in the core. Rejected: Auto as the list's first row, as it was — at the
  top it sits by the column's first country and reads as that country's Auto, and it scrolls away with the
  country in view; Auto as the first item of the country column ("all countries") — the column scrolls and
  Auto chooses, one column doing two things, and folded it would be one more glyph with no name; Auto only
  above the server column — again beside the first country.
- The column folds (the person's review). While the D-pad is in the servers (a row, its ★ or ping), the
  country column folds to flags: 40 instead of 148, and server rows take the width back (names and protocol
  are not cut). Flags stay put, names fade: width 200 ms on the shared curve, names at opacity 100 ms; under
  reduced motion the width jumps and names crossfade over 150 ms. Which flag is which: the country in view
  stays on surface3, and its head at the top of the list («NETHERLANDS 38») puts flag and name side by side;
  ← on the other flags unfolds the column, ring on the country in view (TV12). Unfolded the rest of the
  time: D-pad in the column, on the head, on Auto, on the shelf, on the mascot (TV8, TV12, TV15, TV16).
  Rejected: the column gone entirely — deep in the list you cannot see where you are, or that the left is a
  way back; country codes («NL») when folded — they do not read from the couch (above); an open column over
  the rows, like a Leanback side menu — it would cover flags and names just as ↑↓ on countries is scrolling
  the list. The tablet (K36) does not fold: a finger has no focus, and a column narrowing under a scroll
  would pull a country out from under the next tap; its pinned provider Auto is the same (TB3).
- Ping all (and Play/Pause) measures every server on the tile: the button becomes F1's stop, the ring gauge of the share
  measured, named «Stop ping, 1,800 of 4,241», and a loader stands in the ping slot of those not yet measured until each one's result lands. OK on the stop (or
  Play/Pause) ends the run and the focus stays on the button; the servers not reached keep what they showed before
  (K8 «Ping all runs», a proposal, #725; TV15). The order holds while the run goes.
- At the run's end the list is sorted (the person, 2026-12-27, #1285), and up to 30 servers move to their places as on every other list (K8 «The
  servers move to their places»); the countries' column moves with them. With the focus on the button nothing else changes. With the ring on a server
  (Play/Pause from the list) the ring goes with its server and the list goes with the ring, so OK always chooses the server it is on. A weak stick
  has Reduce motion on by itself (under 1.5 GiB of memory, K40), and there the order changes at once. Rejected: holding the old order while the
  ring is in the list — the list pinged is the list not sorted; no movement on any TV — Reduce motion already tells a weak one from a
  strong one, and a second rule would part them again.
- Update is a loader in the button and «Updating…» in the facts row; an error is a standing F5 warning under
  the head, focus stays on Update: an error has nothing to press, and a toast with no action would leave
  while the person looks for it. A toast with an action on TV takes focus and stands until OK or Back (K35). An empty provider puts focus on the Update icon over the K3 empty state.
- Proposal: a provider with no servers says why in its list's place (K3, «A subscription with no servers»): Update with its word holds the focus, Delete beside it, and the Update icon over them goes (TV191–TV193).
- Where you are in a long list. Chosen: the shelf does not vanish; it folds into a name strip (TvShelfStrip):
  32 high, a tab is the tile's name (Auto and Favourites keep their glyph), the open one surface3 and fg, the
  rest surface and strong-muted; the strip runs to the screen edge into a fade, as the shelf does. Deep in
  the list you see which tile is open, among which, and that the top is a way back. The strip has no focus
  of its own: ↑ from the head lands on it and it unfolds to the shelf, ring on the open tile (TV8); Back
  from anywhere in the list does the same. The cost is one row, deep in the list: under the strip, pinned
  Auto and three servers instead of four; at rest (shelf open) nothing changes (TV9, TV12, TV14, TV15,
  TV16).
- Rejected: a compact sticky head «‹ Example VPN» that takes focus — the head already stands over the list
  and writes the name in full, and a button back to the shelf is an extra D-pad stop that says only up, not
  among what; a shelf that leaves entirely (as it was) — deep in the list the person cannot see where they
  came from, and Home reads as a screen of its own with no way out; the shelf at full height always —
  another 52, a row, and deep in the list; a caption «↑ Providers» at the bottom — it takes no focus and
  names a remote key.
- Three signs: the ring is focus; surface3 is the choice that will start (as a selected row everywhere; the
  check only on the tile it was chosen from, its provider or Favourites); a green dot and «Connected» in the
  second line's place — the node the tunnel goes through (its protocol is in Info). Auto chosen, Amsterdam 1
  connected — both show.

## A row while the server changes (#840, approved 2026-12-17)

- The connection stays up (K9, Switching). The picked row takes the selection at once and, past 0.4 s, «Switching» on its second line,
  body-s muted-fg, after a hollow dot (8, a ring of 1 in accent-green-fg). The filled dot and «Connected» identify
  the last confirmed server while the tunnel holds traffic. The D-pad stays where
  it was. The same in Home with Play (LM29) and on the tablet.
- Rejected: the F1 loader in the row's ping slot — it already means that the ping is being measured (K8).
