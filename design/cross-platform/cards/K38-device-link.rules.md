# K38 · The device link on the phone and the computer — the rules under the card

## Who listens, who connects

- The TV always listens (K34): its code is a QR, an address and a code of 6 characters. The QR carries a
  glitch://link/… link with the direction, the address, the port and that same code
  (glitch://link/to-listener/192.168.1.24:41873/K7QM2X): the camera opens it in the app, the link/ path sets it
  apart from a config link, and the direction picks the flow — Send to TV for a TV that is receiving, Receive
  from TV for a TV that is sending. The phone and the computer only connect, and never listen. Send to TV and
  Receive from TV open on two fields, labelled as on the TV — Address and Code — the same on the phone and on
  the computer. The phone reads a QR in one «Scan QR code» sheet (F20, AM8): the top bar's QR and the form's
  «Scan QR code» link both open it, and a TV code from it opens the link at once, in the flow its direction
  names. There is no longer a code of «the wrong direction»: the code picks the flow, not the screen the
  camera was opened from.
- The link opens as soon as the code is read or Connect is pressed — before anything is chosen to send. An
  error (wrong code, code expired, the TV did not answer) shows straight after the code, not after the choice,
  and the two ends name each other before anything is transferred: above the choice, «To Mi TV Stick» (body
  muted-fg, one line), and under it the TV's address. Rejected: an F19 block with a TV row (devices, the name,
  the address) — a surface block cannot be seen in a surface drawer or sheet, and the person has just typed
  the address or pointed the camera at it. Rejected: choose the config first, then the code — the choice is
  spent on a link that may not open, and the TV's two-minute window runs on while the list is read.
- A typed code ignores case and the hyphen: «k7qm2x» is the same «K7Q-M2X».

## The TV's name and its address

- The name is what the TV says about itself, and anyone on the network can call themselves «Mi TV Stick» (and
  any app or page can open a glitch://link/… link). So wherever the TV's name stands — «To …» above the choice
  (AS23, AP16, AM25), «Receiving from …» (DM7), «From …» above what arrived (DS7, DS8, DP4, DM8, DM9) — the
  address it was reached at stands under it, and never a name with no address. Always, after the camera the
  same as after an outside link or a typed address: one look.
- The name line is body (muted-fg above the content, strong-muted in «Receiving from …»), one line, and a long
  name is cut with an ellipsis. 4 under it, the address: code-s muted-fg, the host only, no port (a port tells
  the person nothing, and the host is there on the TV's screen). The address is never cut: it is a value
  checked by eye (F2) — a full IPv6 of 39 characters (≈ 281) fits a column of 358 whole, and where the column
  is narrower it wraps on its own tokens. In «Receiving from …» both lines are centred. No new line of copy:
  an address is a value.
- The budget: the Russian «Получение с » plus a name of 24–25 characters is about 37 characters of body, ≈ 270
  of the sheet's column of 358; the address under it does not share that width. Rejected: the address on the
  same line, after a space, with no separator — «Получение с <имя>» plus the address (≈ 87 of code-s and a gap
  of 8) runs past 358, and then the name or the address would have to be cut, and the address cannot be cut;
  an IPv6 does not fit on that line at all. Rejected: the address in brackets after the name — the same width,
  and the brackets read as part of the name. Rejected: the address in place of the name — the name helps tell
  one's own TV from several; the rule is the name beside the address, not instead of it.
- A TV with no name — it sent none, or the name is empty after it is trimmed: the word «TV» stands where the
  name would — «To TV», «From TV», «Receiving from TV», «Sent to TV» (RU «Кому: ТВ», «От: ТВ»,
  «Получение с ТВ», «Отправлено на ТВ»), and under it the host, as for any TV (AM31, DM11). The address is
  read once, in
  its code-s role, and the lines stand as they do with a name: the same height, the same look. Why «TV»: it is
  the flow's own word — Send to TV, Receive from TV — the person chose it, the link is with a TV, and no other
  device speaks this protocol. Rejected: the address with its port where the name goes, and the host under it
  («To 192.168.1.24:41873» over «192.168.1.24», as the code has it now) — the address is read twice, and a
  port tells the person nothing; the host where the name goes, with no second line («To 192.168.1.24») — the
  address lands on the name line, which an ellipsis cuts, and an address cannot be cut: «Получение с » and a
  full IPv6 of 39 characters (≈ 380) do not fit in 358; «Unnamed TV» / «ТВ без имени» names the absence and
  is longer, «Получение с ТВ без имени» reads heavily, and it tells the person nothing to do.

## Send to TV

- The way in is adding a config (K7): on step 1, while the field is empty, an F1 link with an icon, «Send to
  TV» (send at 12), at the right end of the Supported formats line; the same on the phone and on the desktop.
  The container is the same — an F6 sheet with no ×, or an F12 drawer; «Send to TV» is a step deeper, with ←
  back to step 1.
- Phone and desktop: the fields Address and Code, and Connect (AM24, AS21); on the phone, at the end of the
  line «Shown on the TV under the QR code», an F1 link with an icon, «Scan QR code» (qr_scan at 12), opening
  the «Scan QR code» sheet a step deeper, with ← back to the fields (AM34). Why there: the line names the QR
  code, and the link is another way to read the same thing, and it is visible first, before the person starts
  typing; like «Send to TV» in K7, it is a link at the end of a line, not a third button. If the two do not
  both fit, the link drops under the line, to the left, and nothing is cut. Rejected: the link under Code,
  before Connect — it is reached only once typing is already the plan, and two actions then sit at the bottom;
  an F1 primary «Scan QR code» above the fields — the camera first again, and it was decided to open on the
  fields; an icon-btn in the sheet's header — a glyph with no word next to ←, and it is not the container's
  action but another way to enter. Once the camera has read a code from a TV that is receiving, it opens the
  link at once and lands on the choice (AM25). Then the choice: one subscription, or one server of your own,
  as K16 choice rows under the overlines SUBSCRIPTIONS and MY OWN SERVERS; nothing chosen, and Send stays
  inactive. Send is a loader in the button, then «Sent to Mi TV Stick», what went, and «Press Add on the TV»:
  on the TV the config waits at step 2.2 of K7 (TV21; B-0648, approved 2026-12-06 — confirmation with no
  config text, TV152–TV154) and is saved only by Add. Done closes the container.
- From a config's options (B-0559, the person's decision, 2026-11-24): «Send to TV» (send) in a server of your
  own's options — after Share, before Delete — and in a subscription's options — after Details, before Delete;
  on the phone, on desktop simple and advanced, and on the tablet; the TV is unchanged. What goes is this
  config: a subscription's address, a link, or a server of your own's config. The container is the one the
  options opened in: a step deeper, with ← back to the list, like Share (SS17, SM24, SM26); the advanced
  table's ⋮ opens a drawer with no ←, like SP3. At the top of the body, the chosen config in the same text as
  its choice row: the name in row-title fg and, 4 on, the server count (body-s muted-fg) or the K8 protocol,
  with no radio, no fill, no ring and no caption. 24 under it, the form; after Connect or a scan — «To <TV>»
  and the address under it, the config still in its place, no list, and Send active at once (SS18, SM25). The
  last press stays: that is where the person sees which TV the config will go to. No new lines. Rejected: a
  list with the config marked (the choice over again, and Send drops to the bottom); a «Sending <name>» row (a
  new line repeating the title); the name in the title (a substitution in six languages, and a long name is
  two lines); the config as an F19 block (it cannot be seen on the surface); the config under «To <TV>» (it
  would jump between steps).
- One config at a time: the protocol knows one message, «here is a config». Rejected: «all servers of your
  own» as one row — the TV can read several links at once (B-0278), but the person sends one server more
  often, and an extra row lengthens a list that is already long; later, if it is asked for.

## Receive from TV

- The way in is Settings › About, its own row «Receive from TV» under Support (K20); one place on every
  shell. Phone: an F6 sheet with no ×, the fields Address and Code, Connect, and a «Scan QR code» link, as in
  Send to TV (DM6). Desktop: an F12 drawer, the fields and Connect. A code from a TV that is sending, read by
  the «Scan QR code» sheet — wherever it was opened from — opens the link and lands on receiving (DM7). The TV
  sends as soon as the link is open: «Receiving from Mi TV Stick» and a loader, then what arrived, in its own
  container.
- A report is step 3 of K28: «Diagnostics report», the summary and the rows, Save and Share (desktop: Save
  primary; phone: Share primary); closing before them asks «Discard the report?». No provider support link:
  the report holds no subscription data. Logs and routes are the K31 preview, with Copy and Share, titled
  «Logs» or «Routes»; there is no «Hide app names» row — the TV applied it before sending (TV33). Rejected:
  showing it again — RecordRedactor works on records, and what arrived is already text.
- Above the content, «From Mi TV Stick» (body muted-fg, one line, an ellipsis) and under it the TV's address:
  the report and the records are someone else's, not this device's. Nothing is written on the device before
  Save, Copy or Share; to close is to throw it out, and the TV will send again.

## Failures

- A wrong code is a typed one only: the error on the Code field, «Wrong code, 2 tries left»; a third wrong try
  closes the TV's listener, and from then it is «Code expired». The code in the QR is the same one, but the
  camera does not mistype it.
- The code has expired — the TV answered at the address, but its listener is closed (time ran out, or three
  wrong codes): the connection is refused. In the form, on the Code field, «Code expired. Press New code on
  the TV»; after a scan, in the «Scan QR code» sheet where the camera was, timer_off, «Code expired», «Press
  New code on the TV» and «Scan again» (AM27).
- The TV did not answer — nothing answers at the address: another network, someone else's VPN, or Wi-Fi client
  isolation. In the form, on the Address field, «TV not reached», and under the fields «Same network on both
  devices» (deviceLink.sameNetwork, the same words as on the TV's screen, K34); after a scan, lan and the same
  words where the camera was (AM28). No line about the VPN: this tunnel does not take the local network (on
  Android the app stays outside the tunnel, on Windows private networks go around the TUN), so a tunnel that
  is up is never the cause; rejected — a hint about the VPN while the tunnel is up: it is untrue, and it leads
  away from the real cause.
- A form error stands on its own field's message line (F2), and the values stay — correct it and press Connect
  again. After a scan the link opens in the «Scan QR code» sheet, where the camera was: an F1 loader,
  «Connecting» in body strong-muted, and under it the host from the code (AM33); a failure stands in that same
  place, laid out as F20's denied — a glyph of 32, what happened in the title, what to do in body muted-fg,
  and 24 on an F1 secondary «Scan again», which brings the camera back (AM27, AM28). The square keeps its
  size, and the sheet does not jump. Rejected: the failure as a step of the form of its own — the person
  scanned, and never saw the fields; handing the sheet over to the form with Connect loading — the failure
  would then land on a field the person did not type. Rejected: the failure as an F8 toast — it goes away, and
  the person needs to read what to check; an F13 dialog — that is for something destructive.
- The lines are DRAFTS until the copywriter; the terms from B-0469: Send to TV, Receive from TV, Address,
  Code, Code expired, Sent to ….
