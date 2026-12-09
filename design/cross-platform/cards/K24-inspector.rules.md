# K24 · Routing Inspector — rules under the card

## The inspector

- The inspector writes while a recording the person started is running (B-0577): 5 minutes, and in the background
  too, into a buffer of the last 2000 routes. Whether the screen is open does not matter. The recording, its time
  and the buffer are below, in «Recording».
- The toolbar is the same strip of 48 as the logs, with no level: the level drives the logs, not the inspector.
  In the level's place — the outcome tabs (below), then an F2 compact search «Search hosts». In the pause's place
  — the recording (the time left and Stop, or the record count and Start recording), Clear, Share. Share opens
  K31. Clear and Share stand where they do for the logs.

## Outcome tabs

- The tabs «All | direct | proxy | reject» keep one outcome's records in the list. The default is All, and it is
  not remembered. This is a K14 segmented control at height 32 — the toolbar controls' height — with tabs of one
  width, 72, at the start of the strip, before the search. On the phone, its own row at the full column, above the
  search. There is no label in front of them: the words are the same as in the Outbound column. The filter and the
  search act together.
- The outcome words are as the engine writes them, in lower case, and they are not translated. «All» is a product
  word, capitalised, and it is translated, like the rules filter's «All». The reject tab is K16's outcome word,
  though Xray-Core writes the tag block.
- The colour is as a K23 log level: the selected tab is K14 green (accent-bg-green, the word accent-green), the
  others strong-muted, and the variants have no colours of their own. This chooses what to show, not where traffic
  goes: colouring the K16 segments says «send traffic here», and All has no colour at all. The outcome's colour
  stays on the records under the tabs.
- Which tab a record falls under: block and a rejection — reject; direct — direct; everything that leaves through
  a server — proxy: the tags proxy and proxy-2, and a route that went to a named server, group or chain (the
  server outcome, K16). Under proxy such a record is written as everywhere else — the target's name in fg with its
  mark.
- Empty — the table's head stays, and under it one row. An empty buffer (before the first recording, or after
  Clear) — «Nothing recorded». A tab or a search that left no route — «No routes» in body muted-fg, at the rows'
  text inset (16; on the phone 12, the row 48), with no illustration — like K16's empty list «No rules» and K30's
  «No notifications» (DRAFT).

## The table

- An overline head, default widths: Time 88 · Net 32 · Host 152 · Source 136 · Inbound 64 · Outbound 160 · Rule —
  the rest, no less than 120. Beside the details column (the table at 780) Host and Source yield to it, down to
  120 each, and Outbound, down to 128. Gap 8. Outbound 160 — from the person's review (q73, B-0632, a proposal):
  the server's name after the flag, whole. A row of 32, padding 0 16, radius 12, code-s on one line with an
  ellipsis: the time and the network in muted-fg, host:port strong-muted, the source and the inbound fg, the
  outcome the core's tag (proxy, proxy-2, direct, block) in K16's colour: proxy accent-green, direct accent-blue,
  block and a rejection accent-pink; the rule fg.
- A route that went to a named server, group or chain (a rule's server outcome, K16) is written as the target's
  name in fg with its mark, as in the Route to choice: a server — a flag 16×12 and the name; a group — vpn_lock 12
  and «<Provider> Auto»; a chain — the servers as flag and name with arrow_forward 12 muted between them, and of
  three — the first → … → the last (the middle one in the K25 details). The parts 4 apart, on one line with an
  ellipsis (F7). Not in the colours of proxy, direct and block: the outcome's colour says where the traffic went
  in general, and the name says where exactly.
- The Rule column is there only while the engine reports a rule — Mihomo. On Xray-Core it is absent, and Host
  takes the rest (Source stays 136 by default). Hover — surface. Selected — a surface3 fill with no ring, and the
  height does not change.

## Column widths (approved 2026-12-02 B-0632)

- The person sets a column's width, in both windows, by the same mechanism and the same look as the servers table
  (K5, K12, B-0436): the edge is dragged in the head. The handle is a hairline of 1 × 12 centred on the head's
  line, in a zone of 24, border, muted-fg under the pointer, fg while dragging, cursor col-resize. A double click
  puts the column's default width back.
- A handle stands in every gap to the right of Host. The column that takes the rest — Rule, and with no rule,
  Host — has no edge of its own and gives the width away. On Mihomo the edge to the right of Host, Source, Inbound
  and Outbound drags that column (to the right — wider, Rule narrower). On Xray-Core the edge to the left of
  Source, Inbound and Outbound (to the left — wider, Host narrower), as in K12, where Server gives the width away.
  Time and Net keep the width of their content (a time of 12 characters, the network's word) and have no edge. The
  table's gap is 8, and the handle's zone is the same 24: it reaches 8 into both columns' heads.
- The minimums keep the head's label and a short value whole: Host, Source and Rule 120, Inbound 64 (INBOUND),
  Outbound 80 (OUTBOUND, the tag proxy-2). A column does not grow past the rest, and the table does not scroll
  sideways.
- The widths are kept on the device between launches, in layout pixels, and they do not depend on the interface
  scale — as for the servers table (there, app_settings.servers_table_column_widths). Its own key:
  app_settings.inspector_column_widths — one width per column for both windows. A width set in one window stands
  in the other. Where the set widths do not fit the table (the simple window, the details column), the rest
  column sits at its minimum, and the set ones yield from right to left down to their minimums. What was saved
  does not change, and in a wide window they return. Columns the simple window does not have (Source, Inbound)
  keep their width for the Table window.
- Rejected: widths separately for each window (two keys) — one column in two windows at different widths, and the
  person would set it twice. A handle the full height of the table, as in DevTools — K12 keeps the handle in the
  head, and one table does not get a second kind of edge.

## The simple window (approved 2026-12-02 B-0632)

- Info in the simple window — a body of 688, the K22 strip on two lines (its rules), the K13 tabs, the toolbar —
  the approved «short desktop toolbar» (K24, B-0577) at both steps. At 640 the search has not even 248 on one
  line, and the first line is tight for Clear with its word, so the tabs, the recording, Clear as an icon-btn and
  Share are the first line, and the search is the second at the full width (IS1, IS2).
- The table keeps Time 88 · Net 32 · Host · Outbound · Rule. By default at 688: Host 168, Outbound 160, Rule the
  rest, 160. Outbound 160 holds the server's name after the flag, whole («Amsterdam 1 Amsterdam 2» — 150; a group
  «Example VPN Auto» — 140). A chain and a long name still end in an ellipsis, and they are whole in the details.
  With no rule (Xray-Core) Host takes the whole rest (328). Source and Inbound are in the K25 details.
- Outbound's room (the person's review, q73: «not enough room under outbound») is given equally to Host and Rule —
  12 each from the former 180. 168 is about 23 code-s characters, «registry.npmjs.org:443» whole. 160 for Rule is
  about 22, «GeoSite category-ru» and «Domain netflix.com» whole, and «Domain bank.example.com» loses its last
  character. The host and the rule are long values that already end in an ellipsis and stand whole in the details,
  and the server's name is what Outbound is read for. Rejected: taking the room from Time or Net — a time of 12
  characters needs 88 whole, and Net is already 32. Putting Outbound back to 128 and relying on dragging the edge
  — by default the server's name is cut again. These are the fields of K24's phone row (host, time, network,
  outcome), which that row already carries without Source and Inbound, plus the rule where the engine reports it.
  TV gives away the logs' Component column the same way (K35, TV32).
- Why Source and Inbound go: Source is the client's address and port on this same device, and across the rows it
  differs by little more than the port. Inbound is almost always tun. Both are needed when one route is read, not
  when the list is scanned, and both stand in the details. Time and Net stay: the time is the recording's order
  and the link to the logs, and the network is 32 and tells udp (QUIC) apart.
- A click on a route opens the K25 details in an F12 drawer over the page, not in a column beside it (K25's rules,
  «The simple window»).
- Rejected: the phone's two-line rows at the full width, as on a tablet (K36) — half as many routes on screen in a
  window with a mouse, where a row of 32 is the desktop's density, and at 640 they would also sit empty on the
  right. Horizontal scrolling of the table with every column — nothing in Info scrolls sideways (K23). Dropping
  Net or Time instead of Source — a gain of 32 or 88 at the cost of the order or of QUIC, and Source in the row
  still barely differs.

## Phone

- The Routing Inspector screen is its own, with a ← header (K21). Clear and Share are icon-btns of 32 in the
  header, in the same places at the right edge as for Logs (there is no pause: its place is the recording). The
  toolbar is 12 below, as for Logs: the recording's row, the outcome tabs at the full column, and under them an
  F2 compact search on its own row at the full column.
- A row of 48, padding 8 12, radius 12, two lines of code-s: host:port fg with an ellipsis, and under it the time
  and the network in muted-fg and the outcome in its colour, or the target's name with its mark, as in the table.
  The slots are 8 apart. The target's name yields first.
