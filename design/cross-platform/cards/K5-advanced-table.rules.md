# K5 · Advanced, table header and details — rules under the card
Status: approved 2026-11-30 B-0595

## servers-table

- A column of 680 with a border on the right, padding 16, gap 16: search, the table header, the contents. It stands at the panel's edge (K2).
- Search is the desktop F2 search field (UI-kit), 32: a surface2 fill, no ring, radius 8; placeholder «Search by name,
  protocol or country». 8 after it, two F1 ghost icon-btn 28 on one axis: reset — update every subscription, pulse —
  ping every server, tips «Update all» and «Ping all»; while the update runs reset shows a loader in the icon's place, and
  while the ping runs pulse is F1's stop, the ring gauge of the share measured, tip «Stop ping, 1,800 of 4,241»,
  which ends it (K8 «Ping all runs», a proposal, #725). F2
  allows one icon-btn on a field; two in the table's toolbar are the exception. With no servers there is no pair — one field.
- Header 24, a border along the bottom, overline (Tektur 500 12/16, +8%, uppercase), muted-fg: Server 208 · ping 56
  to the right · Protocol 120 · Updated 80 to the right, gap 24, insets 8 / 104 — on the right a gap of 24, the K12 row-action cell (a star
  24, then 8, then ⋮ 32) and 16.

## advanced-mode-details

- The status row: a dot of 8 (0.8) and title text in strong-muted, gap 8. With no connection — a divider dot and «Not connected»:
  the person's place is not shown (K9). Connected — an accent-green dot and the server's place, «Amsterdam 1».
- In a proxy mode with no connection the state is K9's phrase, «Proxy not running» or «System proxy not running»
  (SP29, #34, approved 2026-12-17); the other states keep their words, and the mode's chip under them names the mode (K4).
- The status row follows the button and says what K9 says under it (B-0595, the person, 2026-11-30: «it's a
  bug, it should be Connecting…»): connecting — an accent-yellow dot and «Connecting», an error — a danger dot and «Error»,
  the connectionInfo.state words the status under the button writes. Both values are «-», as with no connection: there is no
  session yet. Rejected: «Connecting…» with an ellipsis, as in the person's words (that is the notification's word,
  notification.connecting; the status under the button on Home writes it without one, and one state would read as two
  spellings); «Not connected» until connecting ends (the button is already yellow, and the
  details would argue with it); the server's name while connecting, as when connected (the dot alone would say there is no session).
- A grid of 2 columns, cells from 152, gap 12: Duration | Protocol; Downloaded | Uploaded; IPv4 | IPv6, each with copy after its
  label, an F1 icon-btn · dense 24 with the glyph 12 (disabled while there is no address).
- The label is label-s muted-fg, the value code. With no connection — «-» in muted-fg; connected — values in fg, the protocol as in
  K8: «vless xhttp», vless in the K8 colour, one space, xhttp in muted-fg.

## Details column: the session's facts whole at 1180 × 730 (the person, approved 2026-12-22, #828)

- 1180 × 730 is the window's default and its smallest size, and there the column has 449 above a full SUBSCRIPTIONS footer and the
  mode's line (K4). Every value stands whole in it, in every mode and state, with nothing to scroll to: SP2 and SP5
  connected, SP31 in System proxy, SP1 and SP29 at rest.
- What gives way is empty room. Under Connect there is no gap of the column's own: the 16 that F4 keeps under the dog is the
  room above the state's line (−24). The copy button's 24 adds nothing to its row: 4 come from the gap above the label
  and 4 from the gap to the value, so an address's cell is as tall as the others.
- With no connection Downloaded and Uploaded hold «-» alone, as the other values do: the download and upload icons under
  them said the label again and made the column 20 taller at rest than connected, so the addresses moved at every connect.
- An IPv6 address longer than its cell (228) takes a second line and is never cut at the edge (SP32). The kill switch's line wraps under
  a long state (SP33). Each adds 20, and the values are still whole; only the column's bottom padding scrolls.
- The window at an interface scale above 1 keeps its size, so there the column scrolls.
- Rejected: two subscriptions in place of three (−32) — a provider close to its end leaves Home while the room over the state stands
  empty. The footer's last line dropped (−28) — «nothing running low» is said nowhere else, and alone it does not
  hold a long address. The rows' padding cut to 4 (−24) — the block reads as a dense table beside the servers'. The chip
  moved into the state's row — it puts the window's mode beside the server's state, rejected in K4. A smaller
  dog — Connect is the screen's one focal point, and its size is F4's on this shell.

## Details column

- The server changing under a connection that stays up (K9, #840, approved 2026-12-17; SP30): the dot stays green and the line, which
  names the connected server, reads «Switching to Drexel»; a long name takes an ellipsis. The values stay the running session's, in fg.
  In the table the pick takes the selection at once and the Automatic chip lets go; the pick stands whether the new server answers or not (K9).
- To the right of the table, the rest of the window (444 at a rail of 56): connect-btn F4 (UI-kit) at 151.9 on top, then the details (padding 16,
  gap 24), and the SUBSCRIPTIONS footer at the bottom.
- In the add steps the same F12 drawer as in simple slides over the body: 536, from the rail to the right edge, the full height of the
  body. The scrim lies on the table, and the details column stays under the panel; after Done the drawer closes and advanced Home
  returns.
