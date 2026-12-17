# K5 · Advanced, table header and details — rules under the card
Status: approved 2026-11-30 B-0595

## servers-table

- A column of 672 with a border on the right, padding 12, gap 16: search, the table header, the contents. 8 separates it from the rail.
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
- A grid of 2 columns, cells from 152, gap 12: Duration | Protocol; Downloaded | Uploaded; ip v4 | ip v6 with a copy icon 12,
  8 from the label. With no connection, under Downloaded and Uploaded — download / upload icons at 12.
- The label is label-s muted-fg, the value code. With no connection — «-» in muted-fg; connected — values in fg, the protocol as in
  K8: «vless xhttp», vless in the K8 colour, one space, xhttp in muted-fg.

## Details column

- The server changing under a connection that stays up (K9, #840, approved 2026-12-17; SP30): the dot stays green and the line, which
  names the connected server, reads «Switching to Drexel»; a long name takes an ellipsis. The values stay the running session's, in fg.
  In the table the pick takes the selection at once and the Automatic chip lets go; the pick stands whether the new server answers or not (K9).
- To the right of the table, the rest of the window (444 at a rail of 56): connect-btn F4 (UI-kit) at 151.9 on top, then the details (padding 16,
  gap 24), and the SUBSCRIPTIONS footer at the bottom.
- In the add steps the same F12 drawer as in simple slides over the body: 536, from the rail to the right edge, the full height of the
  body. The scrim lies on the table, and the details column stays under the panel; after Done the drawer closes and advanced Home
  returns.
