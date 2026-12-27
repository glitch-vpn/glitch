# K8 · Ping and protocol — rules under the card
Status: approved 2026-12-07 B-0675

## Ping

- code-s (JetBrains Mono 12/16). The thresholds are the app's ping_badge.dart: up to 150 inclusive — accent-green-fg, up to 500 —
  warning-fg, above that — danger.
- After the number, «ms» in the same code-s, muted-fg. Figma draws «ms» at 8px — under the scale's minimum.
- No reading — «n/a» in danger.
- In the advanced table the number stands alone, with no «ms», aligned right in a column of 56.

## Ping all runs · proposal, #725

- Ping all of a subscription of thousands of servers takes a minute or two, and its results land as they come. While
  it runs, the button that started it is F1's stop, the ring gauge (the person's choice of three, 2026-12-15), and a
  press (OK on the TV, Play/Pause there too) ends the run. One look on every shell: the phone's and the desktop's
  provider choice head (K10), the summary and the count head of a server list (K11, SM10), the advanced table's
  toolbar and group heads (K5, K12), the tablet's head (TB7, K36, LB1) and the TV's button beside Auto (TV15, TV83).
- The stop is the same F1 button in its resting look and states (hover, pressed, focus); in the icon's 16 slot stands
  the gauge: a ring 16 across, stroke 2, its track in border, with the stop square 6 inside, both in the button's text
  colour and no hue, so a quiet head stays quiet. Where Ping all is in words (the tablet's head, LB1) the label is
  «Stop» with the gauge in the icon's slot, and the button holds the width of the wider of «Ping all» and «Stop» in
  the locale, so Update and ⋮ beside it do not move when the run starts or ends.
- What the arc measures: the links measured of the run's total, from the top, clockwise — results that came back with
  a number and those that came back n/a alike, since both are done. The total is the set the run started with: the
  group's servers, or every server for the toolbar's and Auto's Ping all. Before the first result a short arc of 8 %
  stands, so the turn shows from the start. The frames draw the run at about 40 % (1,800 of 4,241; SM10's own
  2 of 5).
- How it moves: the arc eases forward in 300 ms as each batch of results lands, and the whole arc turns a lap in 2 s
  while the run goes, so the waits between the dead servers' timeout waves never read as stuck. With Reduce motion
  the arc stands from the top, grows in steps with no ease and does not turn; between waves it waits, which reads as
  a gauge, since the share is shown.
- Its tooltip and accessibility name carry the count: «Stop ping, 1,800 of 4,241» — the count is part of the string,
  in the locale's digit grouping, and the worded button's name is the same string, beginning with its label. The name
  is read when the button takes focus and is not announced as the count changes (no live region): results land
  many times a second. No hint line and no count beside the button: the rows show each result.
- A press ends the run: the probes in flight end, the links not started are not measured, and the button is Ping all
  again at once, with the focus left on it (the TV, a keyboard). A run that ends by itself closes the ring and the
  button is Ping all again; the faces swap in F1's 200 ms state change, at once under Reduce motion. A press of Ping
  all after a stop starts a new run from nothing.
- The rows: each one not measured yet keeps the F1 loader in its ping slot until its own result lands, then shows
  its number or n/a; the order holds while the run goes and changes once, at its end («The servers move to
  their places», below). A stopped run leaves the rows it did not reach as they were before it, their old number or none; the
  measured ones keep their new number. Update cannot be stopped and keeps F1's loading.
- On the TV the focus stays on the button through the start, the stop and a run that ends by itself (TV15); Back does
  not stop the measurement.
- The three looks weighed are live in `design/explorations/725-ping-stop.html`. Rejected: the brand's four colours
  flowing round the button's contour — the loudest thing on screen for a minute and more, in a head of quiet ghost
  actions, and its gold faint on white; the button's plate filling as a progress bar — its surface3 is the pressed
  state's fill, so a half-run button reads as half pressed, and a 28 button gives a few pixels a tenth; round 1's
  still stop square 12 — it said neither that the run goes nor how far, and a button that only changes its glyph
  reads as idle; a loader that turns into the stop under the pointer and in focus — a finger has no hover, so on the
  phone and the tablet the stop would be a hidden press, and on the TV the focus stays on the button, so its loader
  would never show; a ring 24 across round the stop — off the icon scale and louder than the line glyphs beside it,
  where the gauge stays in the 16 slot; the count in words beside the button — a second status where the rows show
  it; a label «Stop ping» on the tablet — longer than «Ping all» in most locales and it would widen the button; the
  app's other running jobs say «Stop» (Diagnostics, Start recording).

## The servers move to their places (the person, 2026-12-27, #1285)

- When Ping all ends, by itself or by a press on Stop, the list is sorted by the new ping, wherever it is scrolled to, and the
  servers move to their new places all at once (the person, 2026-12-27: «If somebody has scrolled and pressed ping, the servers
  have to be sorted by it, but not with a jerk: let them simply move to their places»). Check ping of one server still moves nothing.
- 300 ms (`gaugeEase`, F14's sheet in) on ease (`stateCurve`), the same for 2 servers and for 30: 22 % of the way at 50 ms, 80 % at
  150. Nothing goes in turns.
- A list of more than 30 servers changes its order at once (the person, 2026-12-27: «better a jerk than waiting for the whole
  animation»). Counted is the list on the screen: the open provider's, Favourites' or the search's servers, on a page, in the sheet and in the drawer; in the Table every line of
  the groups that are open. Auto and the heads do not count.
- The window stands: the list is as long as it was, so its scroll does not change and the same provider stays in sight (#1277).
- No server goes farther than one window and its own row. One from farther off starts that far from its new place, outside the
  window, and comes in over that edge. One that passes from above the window to below it is not drawn. So at most two windows of rows are drawn.
- The window never stands empty (a proposal, #1285). The longest stretch of it with no row is, at any moment of the way and in any order, at
  most one server's step (its row and the gap after it) longer than at rest: a test holds that at every 16 ms. Two rules keep it:
  - A row whose new place is outside the window stands where it was, a plate under all the others, the chosen one too, until they cover it, and is gone at 300 ms.
    Every other row goes straight from its old place to its new one.
  - By their tops at that moment, two rows next to each other are never more than 1.5 steps apart: 96 on the phone, 84 in the desktop's List, 48 in
    the Table. Where any two would be, the distances over 1.5 are cut to it, and all the others grow by one factor, none past 1.5, so that their sum stays. They are counted
    from one step over the window's top to its foot, or from one step over the run's top to its end where those are in sight. If all at 1.5 do not fill it, all are equal. Rows with the same top keep
    the same top.
  - A run is the rows between two places nobody passes, and each run is done apart, so what nobody passes stays put: Auto, the Table's group heads, a
    country that keeps its place.
- Where two cross, each is a plate over its whole step of the list — `bg` on a page, `surface` in the sheet and the drawer —, and the faster goes over the slower. The chosen server
  keeps its `surface3` and goes over them, unless it leaves the window; the one in focus goes over all.
- A server that does not answer shows n/a in its place when the result lands, and at the end sinks with the others to the end of its
  country, of its group in the Table, or of the list where there are no countries (K11). Those that do not answer keep their order among themselves.
- Countries change their order by the same movement, each head with its servers; so do their tabs on the phone and their rows in the
  column, each straight to its place. What is held at the top stays, and the rows pass behind it.
- For the same 300 ms from the change, moving or at once, a press on a row chooses nothing: it puts every row in its place, as a
  touch stops a list that still scrolls, and the next press chooses. So nobody who aimed at one server is connected to
  another. A press that began before the change keeps the server it began on: a finger that is down, or a list that still scrolls,
  holds the change until it ends. A scroll that starts while the rows move puts them in their places first.
- The pointer lights no row while they move; when they stand, the one under it lights up.
- The ring of a keyboard or a remote goes with its server, and Enter or OK chooses that server at any moment. Where its new place is
  outside the window, the list goes with it by as little as shows it whole. The chosen server is not followed: the status names it.
- Reduce motion: the order changes at once, with no fade.
- The sheet and the drawer that choose a server: K11, and the list of providers K10.
- Live: `design/explorations/1285-servers-move.html`, a list of 30 beside one of 60, in the phone's sheet and on its page, in the
  desktop's drawer, its List and its Table, and on the TV. Rejected: each row the whole of its real way — from the end of 30 to the top is four phone screens, a streak and not a
  server; rows one after another — somebody waits for the last; fading out and in — nobody sees which went where; the drawer's spring —
  the same start, but rows still creep at 500 ms; a press that takes the row passing under the finger — a row crosses the window in
  some ten frames, and nobody aims at one; countries that stay while their servers move — the fastest server would not be under the
  first head; every row straight to its place and no more — where one country gave its place to another, half to five sixths of the phone's window was
  black for up to five frames, and it read as cleared; the leaving rows standing and no more — rows that change places inside the window still leave up to three and a
  half of them empty; each row under as many as have passed it — a row hops up to five of its heights between two frames; other curves for other
  rows — holes of three rows and more, and somebody waits; neighbours up to two steps apart — holes of a row and a half.

## Protocol

- code-s, «vless xhttp»: the protocol in its own colour, one space, the transport in muted-fg, no mark between them. A transport
  is not required: awg is one word.
- The colour is the transport's family, not the protocol's: on TLS — vless, vmess, trojan, anytls and an https proxy —
  accent-blue-fg; on QUIC — hysteria, hysteria2, tuic — accent-green-fg; on WireGuard — wg, awg — warning-fg; ss, ssr, mieru and a proxy with no TLS
  — socks, http — strong-muted. The protocol is what the word tells apart.
- Hysteria shows the link's protocol in lower case, defaulting to «hysteria udp». Hysteria2 has no transport word.
  Mieru shows the first binding's protocol, «tcp» or «udp». ShadowsocksR reads «ssr».
- A proxy over https:// is written «https», not «http»: it is a proxy over TLS, it takes the TLS family's colour, and it has no mark. A proxy over
  http:// is written «http».

## An unencrypted server

- A socks:// or http:// proxy sends the login and every destination address in the clear. Such a server is marked everywhere its
  protocol is shown: a list row (K11), a table row (K12), the connection
  details (K5, K22), a server row in F19 (link confirmation, Share K29). https:// is not marked.
- The mark is its own slot, 8 after the protocol line, with no divider: warning 12 in warning-mark, and 4 on a word
  body-s in warning-fg — the colours of every warning about an unprotected channel (an http link in F2, an http subscription in K11). The mark does not
  shrink; the server's name yields.
- In the advanced table's Protocol column (120) the word does not fit in every language: a warning 12 stands alone, and the word is in its
  tip. A connected server shows the mark whole in the K5 details beside the table.
- This is not an error and not a block: the server is chosen and connected like any other. The word «unencrypted» is a draft until
  the copywriter.

## A server whose certificate is not checked · approved 2026-12-23, #933

- A Hysteria2, TUIC, AnyTLS, VMess, VLESS or Trojan link can turn the certificate check off (insecure=1 and its like): the channel is encrypted, but
  whoever is on the path can stand in for the server. The app says so in one short mark. It is not an error and not a block: the
  server is added and connected like any other.
- The mark is the unencrypted server's, with other words: its own slot, 8 after the protocol line, warning 12, and 4 after it the
  word in body-s; it does not shrink, the server's name yields. One link never carries both: with no TLS there is no certificate.
- The words are «TLS unverified», in Russian «TLS без проверки», the glyph and the word both muted-fg.
- Why quiet. Many honest servers have a certificate of their own making and will wear the mark, so it is a fact in the row's own
  grey, told from the transport by its glyph and its font. Yellow stays with what anyone on the path reads, the unencrypted
  server. And the words name what is not checked: «unverified» alone would read as if Glitch had vetted the other servers.
- Where it stands: the confirmation before a server is added (AM36, AS27, TV173, and a server's row in the TV's list of several,
  TV155) and the server's details (the phone's card IM16, the tablet's TB41, the TV's TV174, the advanced window's strip IP14 and
  K5's details SP34), and in the Standard desktop's details above its bar (K4), where the Protocol column widens to hold it.
- A row of a server list and the advanced table's Protocol column do not carry it, though they carry the unencrypted mark. A
  provider who runs on certificates of his own would put it on every row, where it tells no server from another, and beside it
  the unencrypted mark would no longer be seen. The choice it informs is made at the confirmation. Share (K29) and Send to TV do not
  carry it either: the server is the user's own already.
- Measured, body-s: «TLS unverified» 77, «TLS без проверки» 99.
- The limit: the longest line, «vmess tls httpupgrade», with «TLS без проверки» is 274. The confirmation has 334 at 390 and leaves the
  name 52; at 320 it has 264, and there the transport yields, as beside the unencrypted mark. hysteria2, tuic and anytls stand
  whole everywhere. The confirmation holds 52 for the name, so the transport yields before the name does. The
  standard window's two-line strip under a running proxy stands its first line's slots 12 apart, holds the flag and a few
  letters of the name, and cuts the protocol line, never the mark.
- Rejected: «unverified», «не проверен», in the unencrypted mark's yellow — an alarm many honest servers would raise, and it does
  not say what is unchecked; «no certificate check», «без проверки сертификата» — the plainest words, 106 and 153: at 320 the Russian one leaves the
  confirmation 14 for the server's name; «insecure» — an alarm, and what the link calls it, not what it means; «self-signed» — the link does
  not say that, only that the check is off; accent-blue or a new glyph — a third tone for one more mark; a row of its own,
  «Certificate», «Not checked» — a second way to mark a server beside the first; a dialog before Add — the server is added
  as it is.

## The link's security · approved 2026-12-07, B-0675

- The line is «protocol, security, transport»: «vless reality tcp», «vless tls xhttp». The security word is what the link chose
  for the TLS layer, reality or tls; it stands after the protocol and before the transport, one space, no mark between the words.
- Colour: the protocol and the security word take the protocol's colour (the transport's family, as above), the transport is muted-fg. Colour
  sets the security apart from the transport, and the word sets it apart from the protocol. The family's colour says what encrypts the channel, and the security word
  is that layer, so it takes the same colour.
- tls is written, as reality is (the person, 2026-12-06): a line with no word would read both as TLS and as «no security».
- The word stands only where the link chooses the security: vless, vmess, trojan (trojan is always tls or reality). Where the
  protocol itself sets it, there is no word and the line stays as it was: hysteria, hysteria2 and tuic (TLS 1.3 inside QUIC), anytls and https
  (TLS by definition), wg and awg (their own Noise), ss, ssr and mieru (their own encryption).
- With no TLS there is no word, and «none» is not written. VLESS with no TLS (security none, or empty) and no VLESS encryption (encryption none,
  or absent) goes in the clear: an unencrypted mark, as for socks and http — its own slot, 8 after the line (B-0336;
  the person, 2026-12-06). VLESS with encryption, VMess with no TLS (it encrypts itself) and ss — no word and no mark. The protocol's colour
  stays its colour: the mark is what names an open channel.
- A transport is written as the core names it, in full: xhttp (not splithttp), httpupgrade. The longest line is «trojan tls
  httpupgrade», 22 code-s characters, 158; with reality — «vless reality xhttp» and «trojan reality xhttp», 19 and 20: REALITY runs over
  tcp (raw), xhttp, grpc and h2. With the mark: «vless tcp» and the mark — 149.

## The protocol line gets the full width · approved 2026-12-07, B-0675

- The line is not cut: not the protocol, not the security word, not the transport, not the mark (the person, 2026-12-06: «eaten at 320», and on TV with
  the country column open — «vl…»). The server row gives it the room, not shorter words.
- The server row — K11 on the phone, the desktop and the tablet, K33 on TV: the ping sits in the name row, at its right edge, 12
  after the name; the protocol line under them runs the full width of the text block, up to the row's actions (the star, ⋮; on TV —
  up to the button slots). The row's height stays (56 on the phone, 48 on the desktop and TV), the star and the buttons sit on its centre
  line, and pings align on the block's right edge from row to row. The ping is part of the text block, like a value in a title
  row; the rule «everything in the row on one centre line» is for the controls.
- The name is cut no more than now: a ping column already took its width from both lines, and now it takes it only from
  the name line. The name's width is the same: 151 on a phone of 320, 115 on TV with the country column open.
- Measured, phone 320 (body 288): the protocol line has 192 up to the star, it was 144 beside the ping; every line is whole. Phone
  390 (body 358): 262. Code-s 12 is 7.2 a character.
- Measured, TV: the D-pad in the countries, the column open (148) — the line has 167 up to the ★ slot, it was 115, every line whole; the D-pad in the
  list, the column collapsed (40) — 239 up to the ★ slot and the ping check. TV widths are in grid units, before TV_SCALE 1.25.
- Measured, the advanced table (K12): the Protocol column 120 → 160 (22 characters), Server 208 → 168; the mark is one glyph, the word in the
  tip, as before.
- Measured, TV155 and TV157: an F19 row, the address on the right (up to half the width) — the line has 250; every line is whole.
- Favourites (K11): the provider before the protocol line yields first, as before (B-0646); at 320 «Example VPN vless
  reality tcp» fits whole, and with xhttp the provider yields a few characters, not down to «Gl…».
- On TV the ping is now at the text block's edge, not the row's edge: when the D-pad enters the list and the rows gain a ping-check
  slot, the pings shift by 36 — together with the country column collapsing, one reflow of the list (K33, 200ms).
  As a column the pings stay in every state. K33's rule «pings do not move» yields: holding the ping still means
  holding an empty 36 in the name row and cutting the name to 79.
- The limit. An open VLESS on a long transport, with the mark, is longer than the room: «vless xhttp» and the mark — 172 (whole on a phone of 320,
  not on TV with the country column open), «vless httpupgrade» and the mark — 215 (nowhere among the narrow ones). There, as before,
  the transport yields and the mark does not shrink — a question for the person. The mark's word in other languages is the copywriter's budget: beside
  «vless tcp» at 320, up to 103, on TV with the country column open up to 78 («unencrypted» 69; «unverschlüsselt» 85,
  the Russian «незашифрованный» 110, «без шифрования» 97).
- After approval, the ping in the name row and the security word go into every server row (K10–K12, K33, K36, K42) and the places a K8
  line stands (K5, K22, K29, F19, TV155), into the sample data; the Security row of the Server block in K7 (TV86, TV153) repeats the word and
  goes.

## Rejected · B-0675

- The first proposal: the line beside the ping column, where it is short the transport yields first, then the protocol: at 320
  «vless … ⚠ unencrypted», «trojan tls httpupg…», a provider «Gl…»; on TV with the country column open «vl…» (the person, 2026-12-06).
- A glyph instead of the security word (a lock for tls, another for reality): no glyph names REALITY, and it would not be read; and
  there is still not enough room — «trojan», a glyph and «httpupgrade» are 142 against 115 on TV.
- Short transport names («hu», «httpup», «xh»): invented terms, while a provider and a config write the core's name; «trojan
  httpupgrade» did not fit in 115 even with no security word.
- Do not write tls, only reality and the mark: the person wants to see tls; a line with no word would also read as «no security».
- The mark as one glyph on the phone and TV, as in the table: a touch and a remote have no tip, and a glyph with no word is not read.
- A third line, or a taller row (72): row heights would change from server to server, and the list would be a third longer.
- The ping at the end of the protocol line: the protocol line would share its width with the ping again.
- The ping at the row's edge on TV, with an empty 36 in the name row: the name would be cut to 79.
- A TV country column narrower than 148: country names get cut.
- code-s under 12: 12 is the scale's minimum.
- A mark between the words («reality|tcp», «·», «/»): there is no divider between parts of one value; colour tells the parts of one value apart
  (S2).
- The security word in muted-fg, like the transport: «reality tcp» runs together into one grey.
- In strong-muted: a step from muted-fg, and in the dark theme it does not read as different.
- In fg: lighter than the protocol, and it argues with the server's name above the line.
- A tag or a chip around the word: a container in the row; on a selected row (surface3) its fill disappears.
- Weight 500, or small caps «REALITY»: code-s has one weight, 400; small caps are only for overline and the mascot's label.
- The order «vless tcp reality»: the person puts the security before the transport, and «vless reality» is the name providers
  call it.
- «none» as a word: code in place of words; the mark is what says the channel is open.
- A grey protocol colour with no TLS: a second signal beside the mark, and the protocol's colour would change from row to row.
- «tls» on hysteria, hysteria2 and tuic: it repeats what the protocol always has.
- A Security column in the table: a column for a word the line already carries, taken from Server.
- A mark on VLESS with encryption: VLESS encryption is real, and the channel is not open.
