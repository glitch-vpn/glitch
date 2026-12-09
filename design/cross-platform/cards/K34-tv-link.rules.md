# K34 · Android TV, the device link — the rules under the card: the link and the ways to add

## One link, both ways

- TV has no keyboard, camera, clipboard or Share target; a phone or computer with Glitch does. One link
  (B-0473): the TV shows a code, the other device reads it and joins the TV on the local network. Then one of
  two things crosses it: a config onto the TV («Receive from phone or computer», K7 step 2.2 on TV; B-0648,
  approved 2026-12-06 — confirmation with no config text, TV152–TV154) or, from the TV, a diagnostics report
  (About), logs, or Routing Inspector routes (the «Send» button, the screen «Send to another device»).
- The code is a QR (K29, 200 → 250 dp, readable across the room) for the phone's camera; 8 under it,
  «Scan with your phone's camera» (body strong-muted); below, the address and a 6-character code for the
  device that will type them, a computer or a phone. The computer's step is a line on the left of the screen:
  «In Glitch on the other device, choose Send to TV and enter the address and code» on receive (TV19, TV22),
  «…choose Receive from TV and enter the address and code» on send (TV29, TV33), and under it «Same network
  on both devices». Under the code, time left: «Closes in 1:42». No Cancel of its own: the back button in
  the band closes the link (K32), as Back does; while there is nothing to choose, focus stands on it. Once
  it arrives it goes on alone: a config to K7 step 2.2 (B-0648, approved 2026-12-06: TV152–TV154), a send to
  «Sent to …», focus on the back button.
- Time up, or three wrong codes — the code goes out: timer_off where the QR was, the reason, and «New code»
  in focus. A new code is a new port and a new code.
- No network (B-0551; TV69 on receive, TV70 on send — the same on the screens that send logs and routes,
  TV33, TV36): the TV has no address on Wi-Fi or Ethernet, nothing to listen on. The same card as a code
  gone out, in the QR's place: wifi_off, «No network connection», and 4 under it, body muted-fg, what to do
  — «Connect the TV to Wi-Fi or Ethernet»; «New code» in focus tries again. It was «Connection closed» at
  once, and the person never learned the one thing they can fix. Glyph wifi_off. Rejected: lan — it already
  means «TV not reached» on the phone (AM28), two causes under one sign; public_off reads as no internet,
  and the link needs only the local network; listening by itself when the network returns — the listener
  opens only on the person's action (below, security); a hint with no cause, or a cause with no hint — the
  cause says what is wrong, the hint what to do, and on TV the person does not always know where that is.
- While a code that has proved itself is being served (B-0553; TV71 on receive, TV72 on send): the listener
  pauses its own deadline, and «Closes in 1:42» used to jump back to «2:00» until TV21 or TV30. Instead the
  QR square (200) is a surface card, radius 12, where the gone-out code's card stood: an F1 loader and, 12
  under it, «Receiving from <name>» (deviceLink.receivingFrom) or «Sending to <name>», body strong-muted,
  centred, balance, as K38's receive state on the phone; the name wraps and is cut only past the third line.
  A peer that sent no name — «Receiving from another device» and «Sending to another device» (RU «Получение с
  другого устройства», «Отправка на другое устройство»; the person's decision, 2026-11-24): in the name's
  place, the same line. The line under the QR, the address and the code stay, at 0.4: the code is spent, and
  the listener takes one connection at a time. The deadline line keeps an empty line's height. Nothing in
  the column moves, and the card is the only live thing; focus stays on the back button (OK closes the link
  and drops the transfer). Rejected: «Receiving from …» in the deadline's place — the column already meets
  the bottom of the safe area, and a loader plus a name on two lines would leave it; that line forced to one
  — a computer name («DESKTOP-4F7K2QX») cut halfway; a QR dimmed under the card — the modules show through
  the text; the phone's or computer's address under the name, as the TV's address in K38 — that end proved
  the code from this screen, the code says who it is, and it names itself; a frozen deadline reads as a fault.

## Security (to check before code)

- The listener opens only while the link screen is in view, and only on the user's action: a random port on
  the TV's Wi-Fi or Ethernet address (not 0.0.0.0, and not the tunnel interface: its 10.0.0.2 is private
  too), for 2 minutes. One connection at a time, about 10 s for the handshake. Nothing listens in the
  background. No first-party address, no cloud, no relay; no mDNS announcement (rejected: it tells the whole
  network a VPN client is on the TV).
- One CPace handshake (X25519), for the QR and for a typed code. The QR carries a glitch://link/… link: the
  direction, address, port and the same 6-character code
  (glitch://link/to-listener/192.168.1.24:41873/K7QM2X); no separate key. The phone's camera opens it in the
  app, and the link/ path marks it off from a config link. The code is tried only online: three wrong tries
  close the listener. The code lives in memory until close, and is written nowhere. The link lives in the
  app, not in the core.
- Direction (a config inward, or a report outward) is part of the handshake, so the link has no commands.
  Length is checked from the prefix before the body is read, against the app's one ceiling for data. An
  incoming config goes through the same parsers as a paste, and the user sees it on the TV (K7 step 2.2;
  B-0648, approved 2026-12-06 — a summary with no keys and no passwords, TV152–TV154) before anything is
  saved. Outgoing is already cleaned: a K28 diagnostics report (no keys, no UUID, no subscription address,
  no HWID), logs and routes after RecordRedactor and «Hide app names» (K31). Nothing at the other end goes
  further without the user's action.

## What the phone and the computer need (drawn: K38)

- Phone: «Send to TV» while adding a config (the F20 camera reads the TV's code, then the choice — a
  subscription, or one's own server, which is what leaves) and «Receive from TV» (the same camera; a report
  that arrives goes into the K28 Save / Share container, logs into the K31 preview). Computer: the same two
  actions, but Address and Code fields (F2) instead of a camera, because the TV cannot read a computer's code.
- Each side shows which device it is linked with, and does nothing without a confirm: what the phone accepted
  is saved or sent only by Save or Share.
- Drawn in K38 (B-0473): Send to TV is a step deeper than adding a config, AS21–AS26, AP16, AM24–AM29; Receive from
  TV is Settings › About, DS6–DS8, DP4, DM6–DM9.

## Ways to add a config

- TV18 opens from the «+» tile at the end of the shelf, and from the empty Home's only button. F19 rows, no
  descriptions — the label names the way: Receive from phone or computer (first, and the fastest; the same
  words title the link screen, TV19, TV22), Import from file (the system's file picker: storage or USB, a
  .txt holding a link, .json, .conf, YAML; no network), Type a link (the typing overlay over TV18, an F2
  field «Config or subscription link» as wide as the safe area, multiline, and the system keyboard: TV20). A
  file that could not be read is Import from file's second line, in danger-fg (TV49). On the link screen:
  under the QR, «Scan with your phone's camera»; on the left, the typing device's step «In Glitch on the
  other device, choose Send to TV and enter the address and code» (sending from the TV — «…choose Receive
  from TV and enter the address and code») and under it «Same network on both devices»; a code gone out —
  «Code expired». Rejected: that step under the address and the code — in a column of 232 it takes four lines
  and pushes «Closes in» below the safe area; both steps on the left, nothing under the QR — the camera and
  the QR then sit far from the words about them.
- Rejected: an http page from the TV for the phone's browser — no WebCrypto outside a secure context, so the
  key would travel in the clear; a cloud queue and a code on a page — a first-party endpoint; voice input —
  a Google service is what recognises the speech.
- K7 step 4 on TV (B-0574, TV84): after a subscription's first fetch, «Subscription added» opens in two
  columns, like TV63 — lead holds K7's summary and the masked subscription address, no reveal and no copy
  (always in view, not focusable); main holds the TV63 blocks (Updates, Routing profile, DNS); Done, in
  focus, at the band's right edge (as Send on TV28). Rejected: one column in main with Done at the bottom —
  focus on Done would push the summary and the address off the top, and above Update there would be no D-pad
  stop to scroll back to them, while lead sat empty.
- A link from outside, on TV (B-0574, TV85, TV86): a config or subscription opened by glitch:// lands on
  «Add configuration», Add in focus at the band's right, K7's confirmation in main. A subscription is a
  masked row, no reveal and no copy (as TV63: nowhere to copy, and the room sees the screen; http gets a
  yellow frame and a warning); a server is only the Server block, no Connection and no TLS fingerprint (on
  TV that is the shared setting, TV66), a stop for reading and for scrolling. Input is held until the screen
  has drawn, so an OK from the previous screen does not add the link. Rejected: one LinkConfirmBody with
  show/copy buttons, a TLS fingerprint select, and Add at the bottom — the buttons and the select took no
  remote, and broke TV63 and TV66, and Add at the bottom pushed the server's Name and Address off the top.
- B-0648 (TV152–TV154, approved 2026-12-06, q117): a config sent by Send to TV is not shown at K7 step 2.2
  as an editor of the text (TV21 put a WireGuard/AmneziaWG PrivateKey and PresharedKey, the link's UUID and
  password, and the full subscription address on screen). It is shown as a link from outside is — by the
  approved TV85 and TV86 (B-0574), and for the same reason: the room sees the screen. Add in focus at the
  band's right; K7's confirmation in main. A server is only the Server block (name and K8 protocol, address,
  and for a link what it sets: security, SNI, path), no Connection and no TLS fingerprint (TV66). An
  AmneziaWG/WireGuard config has no link — name, protocol and endpoint (TV152); a server link is as TV86
  (TV153); a subscription is a masked row, no reveal and no copy, and http gets a yellow frame and a warning
  (TV154, as TV85). Add goes on to step 3 and step 4 (TV84). No keys, UUIDs or passwords on screen, in any
  form. No new lines. Back and «Home» ask «Stop adding?», as TV21, not a plain close as TV85 and TV86: the
  link is already closed, and the config will not arrive again on its own — the phone would have to send it
  again. Rejected: the TV21 editor with a mask over the secrets — WireGuard with the keys gone cannot be
  read as a decision, and nobody edits a config from the remote; a line «From <name>» over the block — a new
  line, and the sender just proved the code from this screen (as TV71); a «Show» button — nowhere to copy on
  TV, and a secret across the room's screen is what this leaves behind. A link typed on the TV itself (TV20)
  still goes to TV21: the person typed it on this screen. Moving that one onto the confirmation too is a
  question for the person.
- B-0670 (TV155, TV156, approved 2026-12-06, q122): several server links in a config sent by Send to TV, or
  in a link from outside. The same confirmation as TV152–TV154: Add in focus at the band's right, main with
  no lead; the Server block is a list inside one F19 block. Above it, an overline with the count «7 servers»
  — K10's `serverCount` line, which the code already shows; no new lines. The overline stays, the list
  scrolls under it, so the count stays in view. A server row is F19 (desktop, 48): name (row-title) over the
  K8 protocol, with the unencrypted label on socks and http, and at the right the host:port in code-s
  strong-muted, wrapping on tokens, never cut. No flag: the country is known only after the first connection
  (as for one server). No keys, UUIDs, passwords or link text, for the same reason as TV152–TV154: the room
  sees the screen. D-pad: ↓ from Add is the first row; each row is a stop for reading, as the TV63 blocks
  (surface2 fill and the ring, OK does nothing); the list holds the focused row above the bottom fade, and
  at the end the fade goes and the last row sits on the bottom edge (as Home's server list, B-0564); a
  scrolled list is clipped flush under the overline. ↑ from the first row is Add; ← is «Home» in the band;
  Back and «Home» ask «Stop adding?», as TV21. Add adds every server. Rejected: the count alone, as one line
  (what the code does now) — you cannot see what is arriving, or a stranger's server, or an unencrypted one;
  the whole list as one reading stop, paged like a licence text (TV41) — the block is taller than the
  column, the ring around it clips, and you cannot see where you are; count and summary in lead, as TV84 —
  lead would hold one number, and «Servers» would stand twice; the address on a second line under the
  protocol — the grey transport and the address merge into one code-s line; picking servers with checkboxes
  — phone and computer (K7, pasting several links) offer no choice, all are added, and checkboxes on TV are
  extra stops. On phone and computer, several servers from a link open the stepper on the text that was read
  (step 2.1/2.2, B-0278) and have no frame of their own; TV cannot show that text, so only here is there a list.
