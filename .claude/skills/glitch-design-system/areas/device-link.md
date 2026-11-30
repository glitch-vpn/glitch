# The device link (K38; flows A and D)

Part of the `glitch-design-system` skill; read `../SKILL.md` first. The pages win over this digest.

**Send to TV, from flow A** (add config):


- **Send to TV (K38, B-0473; AS21–AS26, AP16, AM24–AM26, AM29, AM31, AM34):** step 1, while the field is empty — at the right
  of the Supported formats line, the F1 link with an icon «Send to TV» (`send` 12), on the phone and on the
  desktop (K7). It opens a step deeper in the same container, with ← to step 1: the F6 sheet without × on the
  phone, the F12 drawer on the desktop, over the home with servers (SS1; AP16 over the servers table). The TV
  already shows its code (TV19: Add configuration › Receive from phone or computer); the TV always listens,
  the phone and the computer only connect. Phone and desktop: «Shown on the TV under the QR code», the fields
  Address and Code (F2 config on one line, code 14/20) and Connect across the width (AM24, AS21); on the phone, at
  the end of the source line, an F1 link with an icon «Scan QR code», which opens the «Scan QR code» sheet a step
  deeper (AM34), and a TV's code it reads leads straight to the choice (AM25). The link
  opens before anything is chosen, so an error shows at once. Then «To Mi TV Stick» with the TV's address under the
  name (the TV names itself, so the name never stands without the address, K38; a TV with no name reads «To TV»
  and the same address under it, AM31) and the choice of one config
  as K16 rows: SUBSCRIPTIONS (the number of servers) and MY OWN SERVERS (the K8 protocol); with nothing chosen
  Send is disabled (AS23 — sending, the loader in the button; AP16, AM25). Sent: `check_circle`, «Sent to Mi
  TV Stick», what went, «Press Add on the TV» — the config waits at K7 step 2.2 on the TV (TV21) and is saved
  only by Add; Done closes (AS24, AM26). The strings are drafts. The card's rules are under Flow D, «K38».
- **Send to TV: failures (AS22, AS25, AS26, AM29; after a scan AM27, AM28):** a wrong typed code — the error on
  the Code field, «Wrong code, 2 tries left» (AS22, AM29); the third wrong attempt closes the TV's listener. An
  expired code — the TV answered at the address but does not listen: in the form, on the Code field, «Code
  expired. Press New code on the TV» (AS26); after a scan, in the «Scan QR code» sheet in the camera's place,
  `timer_off`, «Code expired», «Press New code on the TV» and «Scan again» (AM27). TV not reached — another
  network, someone else's VPN or Wi-Fi client isolation: in the form, on the Address field, «TV not reached», and
  under the fields «Same network on both devices», as on the TV's screen (AS25: the address typed with a
  mistake); after a scan `lan` and the same words in the camera's place (AM28). The values in the form stay —
  correct and Connect again. There is no code of the other direction: the flow is chosen by the code the «Scan
  QR code» sheet read. No toast and no dialog: the failure stands where it is read.


**Receive from TV, from flow D** (diagnostics), steps 5 and 6:


5. **Receive from TV.** The TV sends its diagnostics report, logs or the Routing Inspector's connections
   (TV29, TV33: Send, the code on the screen). They are received in Settings › About: an F19 link row of its
   own, «Receive from TV» (`devices`, ›), under Support (K20) — one place on simple, advanced and the phone.
   Why here: simple has no Info, what the TV sends is what support needs, and its report is collected in
   About › Support on the TV itself. Rejected: Info (simple has none; received logs would read as this
   device's logs), the add sheet (this is not a config), a button in Home's header (a rare action in the
   most expensive place). Phone: the F6 sheet without × «Receive from TV», Address and Code, Connect and, at
   the end of the source line, the «Scan QR code» link into the scanner sheet (DM6; flow A, «QR»). Desktop: the
   F12 drawer, Address and Code, Connect (DS6). The TV listens, the phone and the computer only connect;
   failures as in Send to TV (flow A). A code of a TV that sends, read by the «Scan QR code» sheet — wherever it
   was opened from, the home included — opens the link at once and the sheet becomes the receiving (DM7); there
   is no code of the other direction. As soon as the link is open the TV sends: the loader, «Receiving from Mi
   TV Stick» and under the name the TV's address (DM7); a TV with no name reads «Receiving from TV» and the same
   address under it, once (DM11, K38).
6. **Arrived from the TV.** What arrived opens in a container of its own, with «From Mi TV Stick» and the TV's address
   under the name above the content: the TV names itself, so the name never stands without the address (K38). The report is step 3 of K28: «Diagnostics report», the summary and the rows, Save and Share
   (desktop: Save primary; phone: Share primary); closing before them — «Discard the report?»; no support
   link (DS7, DM8). Logs and connections are K31's preview with Copy and Share, the title «Logs» or
   «Connections», without «Hide app names»: the TV applied it before sending (DS8, DP4, DM9). Nothing is
   written to the device before Save, Copy or Share; closing throws it away, and the TV will send again. The
   strings are drafts.


**K38, from flow D's K-card rules:**


- **K38 the device link (B-0473; `design/cross-platform/cards/K38-device-link.jsx`, frames `screens/A-*-send-to-tv.jsx`,
  `screens/D-*-receive-from-tv.jsx` and, from a config's options, `screens/S-*-send-to-tv.jsx`):** the
  phone's and the desktop's end of K34. The phone reads the TV's QR in the one «Scan QR code» sheet (F20, AM8),
  which opens the flow the code names. Along the link a config goes to the TV («Send to TV», a step of the
  add-config container, K7; flow A) and the TV's report, logs or connections come back («Receive from TV»,
  Settings › About, K20; steps 5 and 6 above), to open in K28's Save and Share or K31's preview. The phone and
  the desktop never listen.
- **K38 who listens, who connects:** the TV always listens (K34): its code is the QR, the address and a code
  of 6 characters. The QR carries a `glitchvpn://link/…` link with the direction, the address, the port and the same
  code (`glitchvpn://link/to-listener/192.168.1.24:41873/K7QM2X`): the camera opens it in the app, the path `link/`
  tells it from a config's link, and the direction picks the flow itself — Send to TV for a TV that receives,
  Receive from TV for a TV that sends. The phone and the computer only connect and never listen. Send to TV and
  Receive from TV open on two fields labelled as on the TV, Address and Code, on the phone and on the computer
  alike. The phone reads the QR in one «Scan QR code» sheet (F20, AM8): the top bar's QR and the form's
  «Scan QR code» link open it, and a TV's code read there opens the link at once in the flow of its direction.
  There is no code «of the wrong direction» any more: the flow is chosen by the code, not by the screen the
  camera was opened from. The link opens as soon as the code is read or Connect
  is pressed, before the choice of what goes: so an error (wrong code, expired code, TV not reached) shows
  right after the code, not after the choice, and both sides name each other before anything goes — above the
  choice, «To Mi TV Stick» (body `muted-fg`, one line) and under it the TV's address. Rejected: an F19 block with a TV row (`devices`, the
  name, the address) — a `surface` block is not visible in the drawer and the sheet, which are `surface`, and
  the person has just typed the address or pointed the camera at it. Rejected: choosing the config first and
  the code after — the person spends a choice on a link that may not open, while the TV's two-minute window
  runs as they read the list. A typed code ignores case and the hyphen: «k7qm2x» is the same «K7Q-M2X».
- **K38 the TV's name and its address:** the name is what the TV says of itself, and anybody on the network can call
  itself «Mi TV Stick» (and any app or page can open a `glitchvpn://link/…` link). So wherever the TV's name stands —
  «To …» over the choice (AS23, AP16, AM25), «Receiving from …» (DM7), «From …» over what arrived (DS7, DS8, DP4, DM8,
  DM9) — under it stands the address the TV was reached at, and never a name without an address. Always: after the
  camera as after a link from outside and a typed address, one look. The name line is body (`muted-fg` over the
  content, `strong-muted` in «Receiving from …»), one line, a long name cut with an ellipsis. 4 under it the address:
  code-s `muted-fg`, the host only, no port (the port tells the person nothing, and the host is on the TV's screen).
  The address is never cut: it is a value checked by eye (F2), so a full IPv6 address of 39 characters (≈ 281) stands
  whole in the sheet's 358, and where a column is narrower it wraps at its tokens. In «Receiving from …» both lines
  are centred. There is no new line of copy: the address is a value. Budget: the Russian «Получение с » and a name
  of 24–25 characters are about 37 characters of body, ≈ 270 of the sheet's 358; the address under it shares no
  width. Rejected: the address on the name's line, after a space with no separator — «Получение с <name>» with the
  address (≈ 87 of code-s and a gap of 8) is wider than 358, so the name or the address would have to be cut, and
  the address cannot be; IPv6 does not fit a line at all. Rejected: the address in brackets after the name — the same
  width, and the brackets read as part of the name. Rejected: the address in place of the name — the name helps to
  recognise one's own TV among several; the rule is the name beside the address, not instead of it.
- **K38 a TV with no name (AM31, DM11):** a TV that did not send a name, or whose name is empty once cleaned,
  reads «TV» in the name's place — «To TV», «From TV», «Receiving from TV», «Sent to TV» (RU «Кому: ТВ», «От: ТВ»,
  «Получение с ТВ», «Отправлено на ТВ») — and under it the host, as for any TV. The address reads once, in its own
  role, code-s; the lines stand as with a name, the same height, the same look. Why «TV»: it is the flow's own
  word — Send to TV, Receive from TV — the person chose it themselves, they connect to a TV, and there are no
  other devices on this protocol. Rejected: the address with its port in the name's place and the host under it
  («To 192.168.1.24:41873» over «192.168.1.24») — the address reads twice, and the port tells the person
  nothing; the host in the name's place with no second line («To 192.168.1.24») — the address would stand in the
  name's line, which is cut with an ellipsis, and the address cannot be cut: «Получение с » and a full IPv6 of
  39 characters (≈ 380) do not fit 358; «Unnamed TV» / «ТВ без имени» — it names the absence, it is longer,
  «Получение с ТВ без имени» reads heavily, and it says nothing the person could do.
- **K38 Send to TV:** the entry is in adding a config (K7): step 1, while the field is empty, the F1 link
  with an icon «Send to TV» (`send` 12) at the right end of the Supported formats line; the same on the phone
  and the desktop. The container is the same — the F6 sheet without × or the F12 drawer; «Send to TV» is a
  step deeper with ←, back to step 1. Phone and desktop: the fields Address and Code and Connect (AM24, AS21);
  on the phone, at the end of the «Shown on the TV under the QR code» line, an F1 link with an icon «Scan QR code»
  (`qr_scan` 12), which opens the «Scan QR code» sheet a step deeper with ← back to the fields (AM34). Why there:
  the line names the QR code, and the link is another way to read the same thing, seen first, before the person
  starts typing; like «Send to TV» in K7 it is a link at the end of a line, not a third button. Where the line
  and the link do not both fit whole, the link drops under the line, at the left, and nothing is cut. Rejected:
  a link under Code before Connect (it is reached after the person decided to type, and two actions stand at the
  bottom); an F1 primary «Scan QR code» over the fields (the camera first again, and it was decided to open on
  the fields); an icon-btn in the sheet's header (a glyph with no word beside ←, and not an action of the
  container but another way of input). A TV's code the camera reads, if the TV receives, opens the link at once
  and stands at the choice (AM25). Then the choice: one
  subscription or one server of one's own as K16 choice rows under the overlines SUBSCRIPTIONS and MY OWN
  SERVERS; nothing chosen, Send is disabled. Send — the loader in the button, then «Sent to Mi TV Stick», what
  went and «Press Add on the TV»: on the TV the config waits at K7 step 2.2 (TV21) and is saved only by Add.
  Done closes the container.
- **K38 one config at a time:** the protocol knows one message, «here is a config». Rejected: «all my own
  servers» as one row — the TV will read several links at once (B-0278), but a person sends one server more
  often, and an extra row lengthens an already long list; later, if asked.
- **K38 Receive from TV:** the entry is Settings › About, a «Receive from TV» row of its own under Support
  (K20); one place on every shell. Phone: the F6 sheet without ×, the fields Address and Code, Connect and the
  «Scan QR code» link, as in Send to TV (DM6). Desktop: the F12 drawer, the fields and Connect. A TV's code that
  sends, read by the «Scan QR code» sheet from wherever it was opened, opens the link and stands at the
  receiving (DM7). The TV sends as soon as the link is open: «Receiving from Mi TV Stick», the TV's address
  under the name and the loader, then what arrived, in its own container. The phone sheet's icons (`LinkContainer`, `RecordShare`): `devices`
  for «Receive from TV» (Send to TV has ← instead), `support_agent` for the report, `clarify` for Logs,
  `category_search` for Connections.
- **K38 what arrived:** the report is step 3 of K28: «Diagnostics report», the summary and the rows, Save and
  Share (desktop: Save primary; phone: Share primary), «Discard the report?» when closed before them. There is
  no provider support link: the report holds no subscription data. Logs and connections are K31's preview with
  Copy and Share, the title «Logs» or «Connections»; there is no «Hide app names» row — the TV applied it
  before sending (TV33). Rejected: showing it again — `RecordRedactor` works on records, and text arrived.
  Above the content, «From Mi TV Stick» (body `muted-fg`, one line, an ellipsis) and under it the TV's address: the
  report and the records are another device's, not this one's. Nothing is written to the device before Save, Copy or Share; closing
  throws it away, and the TV will send again.
- **K38 failures:** a wrong code — only a typed one: the error on the Code field, «Wrong code, 2 tries left»;
  the third wrong attempt closes the TV's listener, after that «Code expired». The code from the QR is the
  same, but the camera does not mistype it. An expired code — the TV answered at the address, but its
  listener is closed (the time ran out or three wrong codes): the connection is refused. In the form, on the
  Code field, «Code expired. Press New code on the TV»; after a scan, in the «Scan QR code» sheet, `timer_off`
  in the camera's place, «Code expired», «Press New code on the TV» and «Scan again» (AM27). TV not reached —
  nothing answers at the address: another network, someone else's VPN or Wi-Fi client isolation. In the form,
  on the Address field, «TV not reached», and under the fields «Same network on both devices»
  (`deviceLink.sameNetwork`, the same words as on the TV's screen, K34); after a scan, `lan` and the same words
  in the camera's place (AM28). There is no line
  about VPN: the app's own tunnel does not take the local network (on Android the app is outside the tunnel,
  on Windows private networks go past the TUN), so a tunnel that is up is never the cause; rejected: a VPN
  hint with the tunnel up — it is untrue and leads away from the real cause.
- **K38 failure layout:** a form error stands in its field's message line (F2), the values stay — correct
  and press Connect again; the notes under the fields are body `muted-fg`, no fill or icon (notes in the
  content, F5). After a scan the link opens in the «Scan QR code» sheet in the camera's place: the F1 loader,
  «Connecting» in body `strong-muted` and under it the host from the code (AM33). A failure stands there too,
  laid out as F20's `denied`: the glyph 32 `muted-fg`, 12, what happened in title, 4, what to do in body
  `muted-fg`, centred and balanced, and 24 under them the F1 secondary «Scan again», which returns the camera
  (AM27, AM28). The square keeps its size, so the sheet does not jump. Rejected: a failure as a step of the form
  (the person scanned and did not see the fields); handing the sheet to the form with Connect loading (the
  failure would stand on a field the person did not type). A state in the container's body (failed, sent, receiving) is laid out as K3's:
  centred, 48 above and below at the least; in the drawer, whose body is the window's height, in the middle
  of it. Sent: `check_circle` 32 in `accent-green-fg`, «Sent to <TV>» in title, what went and what the TV asks
  next in body `muted-fg`. Receiving: the F1 loader and «Receiving from <TV>» in body `strong-muted`, and 4 under
  the name the TV's address, both lines centred.
  Rejected: a failure as an F8 toast — it leaves, and the person has to read what to check; an F13 dialog —
  it is for the destructive.
- **K38 form and scanner:** Address and Code are labelled in label, 8, the F2 config field on one line (code
  14/20: an address and a code are values typed from the TV's screen) with its message line, 16 apart; one
  line under the title says where they come from, «Shown on the TV under the QR code» (body `muted-fg`), and on
  the phone the «Scan QR code» link at its right end. The form opens empty with the focus in Address, Connect
  disabled (AM24, DM6). The camera is the F20 sheet's, not the form's: a code is read as soon as it is in the
  square, there is nothing to press. Connect is a full-width F1 secondary, disabled until both fields hold a
  value, loading while the link opens; Send is disabled until one is chosen, loading while it goes; Done and
  «Scan again» are full-width F1 secondaries. A choice row's second line is a subscription's server count or a server's K8
  protocol, with no flag. The strings are DRAFTS until the copywriter; the terms are B-0469's: Send to TV,
  Receive from TV, Address, Code, Code expired, Sent to ….

- **Send to TV from a config's options (flow S step 23; B-0559; SS16–SS18, SP13, SM23–SM26, AS11, AP9, AM13):** the same K38 form one step
  deeper in the container of the options, with the chosen config on top. The rules are in `areas/servers.md`, step 23.
