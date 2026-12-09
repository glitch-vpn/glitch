# B-0473: Diagnostics, logs and the Inspector can be sent to another device of the user's

Domain: app-ui, data, platform, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-11-16, the person's review of the TV design (B-0469)
Related: B-0469, B-0405

## What happens

A TV has no share target and no file a user can reach, so its diagnostics report (About), its logs and
its Inspector cannot leave the box. The phone and the desktop save or share them through the system.

## What should happen

Each of the three can be sent to the user's phone or desktop app. The same device link carries a
config from the phone to the TV (B-0469, «Receive from phone»): a short-lived listener on the LAN with a
one-time key in a QR, never a first-party endpoint. Nothing leaves the device until the user starts it,
as CLAUDE.md's rule on diagnostics says.

## Notes

The link is one mechanism in both directions; it gets a security review before it is built.

## Card (design: the phone's and the desktop's side)
Goal: The pages draw the phone's and the desktop's side of the device link, so the TV's frames have
somewhere to connect: Send to TV in the add-config flow, and Receive from TV for the report, the logs
and the Inspector a TV sends.
Out of scope: code; the TV's side, drawn (TV18–TV22, TV29, TV30, TV33 in `screens-tv-add.jsx`, K34);
the protocol, decided separately.
Domains: design — `design/Cross-platform app.dc.html` and `design/cross-platform/`, the add-config flow
(K7) and the K28 and K31 cards, on the phone and on the desktop.
Contract: none.
Design:
- The TV always listens and the phone or the desktop always connects to it; the phone and the desktop
  never listen (B-0469, «The device link: security notes»).
- Send to TV: a way in the add-config flow beside paste and QR. The phone reads the TV's QR with F20's
  camera; the desktop types the address and the code the TV shows (two fields). Then which config goes,
  sending, sent, and the failures: wrong code, the code expired, the TV not reached (another network, or
  a tunnel that keeps the LAN out).
- Receive from TV: the phone reads the code TV29 or TV33 shows, the desktop types it. A received report
  opens in K28's Save and Share, received logs or Inspector rows in K31's preview; nothing is stored
  before Save or Share.
- Where Receive from TV lives on each platform: the designer proposes, and says why.
- The pages win where they disagree with this card; the `glitch-design-system` skill's «Review rules»
  apply.
Copy: English drafted on the frames, with the terms B-0469 lists after the person's second review (Send
to TV, Receive from TV, Code, Address, Code expired, Sent to …).
Flows: none yet; the person reviews the pages.
Done when: `python -I tool/design/design_index.py` is rerun and committed; each new frame renders from
disk with the `tool/design/` screenshot tool and has been looked at; the `design-system-sync` digest is
not touched.
Base: oss at 942ad064.

## The protocol, researched 2026-11-18

Read from the code and the docs; nothing was run live.

- **Where: in the app, in Dart.** The link carries files between the user's devices and has nothing to
  do with the VPN, so it does not go into the core (the person, 2026-11-18). Every end runs the same
  Flutter app, so the protocol still exists in one place, and no core release chain is needed.
- **One handshake for both paths: CPace** on its X25519 suite (CPACE-X25519-SHA512,
  draft-irtf-cfrg-cpace-21, with the RFC Editor), then the payload as one ChaCha20-Poly1305 frame.
  Noise NNpsk0 keyed from a typed code of about 40 bits lets anyone who sees the first message try
  every code offline; CPace makes every guess online, so three tries close it. The QR carries the
  address, the port and the same code, and a separate 256-bit key adds nothing. X25519,
  ChaCha20-Poly1305 and HKDF come from the `cryptography` package (Apache-2.0), SHA-512 from `crypto`,
  already a dependency. No PAKE exists on pub.dev, and no audited CPace exists anywhere: the app's own
  is the draft's few steps plus Elligator2's map to curve25519 (RFC 9380), checked against the draft's
  test vectors for this suite, and reviewed for security before it merges. Where the interface address
  comes from on Android 11+ is checked first, since listing interfaces is restricted there.
- **The LAN with a tunnel up needs no change.** On Android the app's own package is always outside its
  tunnel (plugin `SplitTunnelApps.kt`), so the TV's listener and the phone's socket use the Wi-Fi. On
  Windows the app always sets `localNetworksDirect: true` (`routing_rules_service.dart:435`), and both
  engines leave 10/8, 172.16/12 and 192.168/16 off the TUN. A test pins `localNetworksDirect`, since
  the link depends on it. At targetSdk 37 Android asks for `ACCESS_LOCAL_NETWORK` (Flutter 3.44.6
  targets 36).
- **Changes to B-0469's security notes.** Connections are taken one after another, each with a
  handshake deadline of about 10 s, instead of one connection for the whole two minutes, which any
  device on the LAN could hold; three failures still close the listener. The direction (a config in,
  or a report, logs or Inspector rows out) is bound into CPace's channel identifier, so «no commands»
  is held by the key. Both directions are capped on the length prefix before the body is read, at the
  app's one payload ceiling (`maximumPayloadBytes`, `payload_limit.dart`) passed in from Dart, not a
  second number. The bind address is the physical interface's, not «a private address»: the TUN's
  10.0.0.2 is private too. The open risk of LAN traffic going into the tunnel is closed by the point
  above.
- **To walk on the stick:** Android's always-on lockdown, another vendor's VPN on the phone or the
  desktop, and Wi-Fi client isolation.

## Design drawn, 2026-11-18

designer, ee22e4f7 and 6a012ab7: K38 (the link on the phone and the desktop, `kit-link.jsx`), with K7,
K20, K31 and K34 changed. Flow A, Send to TV: AS21–AS26, AP16, AM24–AM29. Flow D, Receive from TV:
DS6–DS8, DP4, DM6–DM9. Drawn as the designer recommends, for the person's review:
1. Receive from TV is a row of its own under Support in Settings › About, on every shell: the only place
   all three have, and what a TV sends is for support.
2. Send to TV is a link at the right of step 1's Supported formats line, while the field is empty, not
   a third button beside Paste and QR: those bring a config in.
3. The link opens as soon as the code is read, and the config is chosen after, so a failure shows at
   once and the TV's two minutes are not spent reading a list.
4. One config per send.
5. A failure sits in the message line of the field it concerns, or in the camera's place after a scan;
   no toast, no dialog.
6. Received logs and connections show no Hide app names row: the TV applied it before sending.
7. A received report has no provider support link.
8. Glyphs: `devices` for Receive from TV, `send` for Send to TV, `lan` for TV not reached.

The person, 2026-11-18: the code is 6 characters.

- Cost: Plan (research, Opus), about 146k tokens, 60 tool calls, 8 minutes; designer (Opus), about
  378k tokens, 86 tool calls, 17 minutes.
- When TV29 lands: whether Back from a TV report never sent asks «Discard the report?», as the phone's
  does (slice 9 of B-0469 leaves without asking while there is nowhere to send it).

2026-11-18, the second round (designer, a50d8435 and 87a2409d): the code is six characters, drawn as
`K7Q-M2X` (30 bits; case and the hyphen ignored), on TV19, TV29, TV33 and K34, and on the desktop's
code field (AS21–AS26, AM29, DS6). The phone's scrolled settings frames take their cut from a
section's own rows, so About's new row moves none of them; NM2 shows CONNECTION and no longer all of
About. Still to change on the pages with the person's review: K34's security rule and K38 describe a
256-bit key in the QR and Noise NNpsk0, where the protocol above has CPace and the same code in the
QR. The `glitch-design-system` digest still says eight characters, and runs once the person approves.
- Cost: designer (Opus), about 315k tokens, 81 tool calls, 15 minutes.

## Approved, 2026-11-18

The person reviewed the frames and approved them as drawn, with the eight choices above: "it all looks
great".

## Card (code, part 1: the link's protocol)
Goal: Two of the user's devices on one network exchange one payload over an authenticated, encrypted
link opened by a six-character code: a config to the TV, or the TV's report, logs or Inspector rows
from it.
Out of scope: every screen (parts 2 and 3); what a received payload becomes (the add flow's parsers,
K28's Save and Share, K31's preview, all as they are).
Domains: data (`lib/data/net/device_link/`, a new folder of `lib/data/net/`, placed in its area).
Contract: this part is the contract the screens build on: a listener the TV opens and a client the
phone or the desktop opens, each yielding the payload or a typed failure (wrong code with the tries
left, code expired, peer not reached, too large, closed). One mechanism: a received config is text
handed to the add flow's existing parse, as a paste is; a sent report or log is the bytes the
existing Save and Share already produce.
Design: none on screen; the protocol section above is the specification:
- CPace on CPACE-X25519-SHA512 (draft-irtf-cfrg-cpace-21), the app's own, checked against the draft's
  test vectors for this suite; X25519, ChaCha20-Poly1305 and HKDF from the `cryptography` package
  (its licence and dependencies checked first, nothing that phones home), SHA-512 from `crypto`;
- the code: six characters drawn as `K7Q-M2X`, case and the hyphen ignored, from an alphabet without
  look-alike characters; the QR carries the address, the port and the code;
- the TV listens only while its screen is open, on a random port bound to its Wi-Fi or Ethernet
  address (never the tunnel's, never 0.0.0.0), for two minutes; connections one after another, each
  with a handshake deadline of about 10 s; three failed handshakes close the listener; one transfer,
  then closed; nothing in memory survives it;
- the direction (a config in, or a report, logs or Inspector rows out) is bound into CPace's channel
  identifier; the payload is one frame, capped on its length prefix at `maximumPayloadBytes`
  (`lib/data/sources/payload_limit.dart`) before the body is read;
- the interface address on Android 11+ comes from a source that works there, checked first;
- `localNetworksDirect: true` (`lib/data/vpn/routing_rules_service.dart`) is pinned by a test, since
  the link depends on it on Windows.
Copy: none; failures are typed for part 2's words.
Flows: none on screen; a loopback test of both ends in one process, and a manual run between the
phone and the stick over adb before part 2 builds on it.
Done when: the CPace test vectors pass; tests of every failure (wrong code to three tries, expiry,
deadline, oversize prefix, a peer sending in the wrong direction, a second connection while one is
held); `flutter analyze` clean; the tests `tool/areas.dart` names pass; `--check` passes; a
security-reviewer and a domain-reviewer (xhigh) before it merges.
Base: oss at the commit this part starts from.

## Part 1 built, 2026-11-18

domain-dev, fab5c39a, c6a3f755, 35c06788 (branch, not merged; a security review is running). In
`lib/data/net/device_link/`: `LinkListener.bind` and `exchangeWithListener`, each ending in the payload
or a sealed `LinkFailure` (`LinkWrongCode(triesLeft)`, `LinkCodeExpired`, `LinkAttemptsExhausted`,
`LinkPeerNotReached`, `LinkPayloadTooLarge`, `LinkClosed`); `LinkDirection`; the code (`K7Q-M2X`,
Crockford base32, look-alikes accepted); `findLinkAddress`. Every CPACE-X25519-SHA512 vector of the
draft's appendix passes. The client proves the code first and the listener answers, so every guess
that reaches the proof is counted and a connection dropped before it costs nothing; the receiver sends
a receipt; the handshake has 10 s and a proven peer 60 s for the payload. `cryptography` 2.9.0 added
(Apache-2.0; its dependencies are Google's and already in the tree; no network code). On the phone
(Android 13) `NetworkInterface.list` gives `wlan0` with its address.

Decided by the coordinator:
- A peer in the wrong direction reads as a wrong code and costs a try: the direction is in the
  handshake, as asked. The TV's screen names what to choose on the other device, and the QR carries
  the direction too, so a scan in the wrong flow is told so before it connects (part 3).
- Whether the crypto runs off the UI isolate is measured in part 2, on the stick, with the largest
  real payload (2000 log lines).
Still to see live: `findLinkAddress` on the stick (Android 10) and on Windows with a tunnel up (it
excludes tunnels by name, a guess until seen); phone to stick; Android's always-on lockdown, another
vendor's VPN, Wi-Fi client isolation.

- Cost: domain-dev (Sonnet), about 176k tokens, 77 tool calls, 18 minutes.

## Part 1 reviewed, 2026-11-18

security-reviewer (Opus), two rounds with probes: the attempt limit could be beaten by a tag landing at
the deadline (reproduced, fixed and rechecked: 0 hits), the client connected to any address (fixed:
private IPv4 only, no loopback), and smaller holds on bind, stalled peers, close, wiping and errors;
nothing blocking after the second round. Accepted: a private address outside the LAN (Dart gives no
prefix length), reached only by a CPace share.

domain-reviewer (Opus, xhigh): the contract cannot carry the approved flow (choice 3: the link opens
as soon as the code is read and both ends name each other before the config is chosen); «Code expired»
never reaches the client; the TV's payload is fixed at bind while TV33 toggles Hide app names beside a
live code; a client cannot cancel; `bind` lets a `SocketException` escape; public test parameters can
loosen the three security properties; `LinkAbort` is a second way to carry a failure; no shared
format for the QR and the typed address; and smaller points.

Decided by the coordinator, for the next round:
- A connection, not one call: the client opens and gets the peer's name, then sends or receives, and
  can close at any point, after which nothing is delivered and no receipt is sent. Each end sends its
  device name inside the encrypted channel after the handshake, never in the clear. Once a peer is
  proven, the listener's two minutes stop counting and the person has two minutes to choose.
- A refused connection reads as «Code expired»; no route or no answer as «TV not reached».
- The TV's outgoing payload is asked for when a proven peer wants it, so TV33's switch needs no new code.
- The device's name comes from the platform (Android's device name, the Windows computer name),
  through the app's own platform channel or a licence-checked package.
- Failures are thrown and caught as `LinkFailure` itself, as `StoreFailure` is; a test seam that can
  loosen a security property is `@visibleForTesting`, and that rule goes to `docs/code-style.md`.
- The QR's content and the typed address each get one read and one write in the link's folder; the QR
  carries the direction.

## Part 1 merged, 2026-11-19

fab5c39a..960be704 on oss: the link is a connection. The TV calls `LinkListener.receive` or `send`
(with `code`, `closesAt`, `peerNames` and an `outcome` naming the peer; `outgoing` is asked only when a
proven peer wants it); the phone or desktop calls `openLinkToSend` or `openLinkToReceive`, whose
connection has `peerName`, one `send` or `receive`, `close()` and `listenerEnded`. Names travel
encrypted after the handshake. The QR reads `glitch-link:1:<direction>:<ip>:<port>:<code>` and the
typed endpoint `<ip>:<port>`, each read strictly (`link_invitation.dart`). The device's name comes
from Android's `device_name` through `io.github.glitchvpn/device` and from `COMPUTERNAME` on Windows.
`docs/code-style.md` gained §4.9 (a sealed failure thrown inside a folder), §4.10 (a connection
opened, named, then one transfer) and §5.7 (a seam that can loosen security is `@visibleForTesting`).
Walked live between the phone and the stick in both directions with a probe app, since removed.
Four security passes and two code reviews; what is left is B-0520. For parts 2 and 3: a peer's name is
shown in its own bidi isolate, on one clipped line with an ellipsis; a screen closes an open
connection it leaves; whether the crypto runs off the UI isolate is measured on the stick (a debug
send took several seconds on the phone).

- Cost: domain-dev (Sonnet), about 272k tokens, about 130 tool calls over three rounds, about 32
  minutes; domain-dev (Sonnet, high, the reshape), about 305k tokens, about 70 tool calls over two
  rounds, about 27 minutes; security-reviewer (Opus), about 270k tokens, about 85 tool calls over four
  passes, about 29 minutes, two blocking findings in the first; domain-reviewer (Opus, xhigh), about
  303k tokens, about 115 tool calls over two passes, about 20 minutes, one blocking finding in the first.

## Decided, 2026-11-19 (the person)

The TV's codes open the app from a phone's own camera:
- the device link's QR, in both directions (TV19 for a config to the TV; TV29, TV33 and the
  Inspector's Send for a report, logs or connections from it), becomes a link under the app's
  registered scheme, `glitchvpn://`, which opens Send to TV or Receive from TV with the address and
  the code filled; nothing moves until the person chooses what to send or accepts what arrives, and
  the address rule (a private IPv4 only) holds for a link from outside as for a scan; the app's own
  scanner reads it too. `link_invitation.dart`'s `glitch-link:1:…` form changes to it, and
  `incomingLinkFrom` (`docs/map/data.md`, *A link from outside*) gains the form;
- an own server's Share on the TV (TV58, B-0469) shows a `glitchvpn://` server link, the existing
  incoming form, so a phone's camera opens Add configuration with it.
The TV's instruction lines change with it (TV19, TV22, TV29, TV33, TV58): the copywriter drafts them
for the person's approval.

## Card (code, part 2a: the codes a phone's camera opens)
Goal: The device link's code is a `glitchvpn://` link a phone's camera opens into Send to TV or Receive
from TV with the address and the code filled, and an own server's Share on the TV is a `glitchvpn://`
server link that opens Add configuration.
Out of scope: every screen (the TV's and the phone's are their own parts).
Domains: data (`lib/data/net/device_link/link_invitation.dart`; the incoming link,
`docs/map/data.md` › *A link from outside*).
Contract: the invitation's writer and reader take the `glitchvpn://` form in place of `glitch-link:1:…`
(the reader keeps its strictness: IPv4 only, four plain numbers, a port of 1–65535, six code symbols,
the direction); `incomingLinkFrom` gains an incoming device link carrying the invitation; the writer of
an own server's share link is the existing incoming server form's counterpart, or added beside it if the
tree has none. One mechanism: the device link is one more form of the link from outside, read on the
same worker, under the same length cap and cleaning.
Design: none on screen.
Copy: none.
Flows: none on screen; tests.
Done when: the reader refuses what it refused before (the NUL case, leading zeros, a public address
still reaches the client's own refusal) and the incoming path refuses the device link over its cap or
malformed; a round trip of each form; `flutter analyze` clean; the area's tests pass; `--check`
passes; a security-reviewer before it merges (a link from outside).
Base: oss at c6e41484.

## Part 2a merged, 2026-11-19

46f6fb26..e7b3f5d4: the device link's code is `glitchvpn://link/<to-listener|from-listener>/<ip>:<port>/<code>`,
read strictly (printable ASCII only, matched whole against an ASCII pattern, then range-checked) and,
from outside, as `IncomingDeviceLink` on the same worker under the same cap; any link with a line break
is refused. An own server's share is `glitchvpn://import/<base64url of its link>` (`serverShareLink`, one
server only). For the screens (part 2b), written in `docs/map/data.md`: a link from outside only fills
Send to TV or Receive from TV; the screen shows the decoded address, port and direction, the peer's name
beside the address and never instead of it, and nothing connects until the person taps. For TV58: a
server whose share link is too long for a QR (over about 2200 bytes raw) needs a state that still shows
the link. The whole suite passed (5965). The security review found nothing blocking.

- Cost: domain-dev (Sonnet), about 145k tokens, 77 tool calls over two rounds, 14 minutes;
  security-reviewer (Opus), about 94k tokens, 29 tool calls, 5 minutes, no blocking findings.

The person approved the TV's instruction lines (2026-11-19): `deviceLink.scanWithCamera` «Scan with your
phone's camera» / «Отсканируйте камерой телефона» on TV19, TV22, TV29, TV33 and TV58;
`deviceLink.chooseSendToTv` and `chooseReceiveFromTv` for the computer only, «In Glitch VPN on a
computer, choose Send to TV and enter the address and code» / «В Glitch VPN на компьютере выберите
«Отправить на ТВ» и введите адрес и код», and the same with Receive from TV / «Получить с ТВ».

## Card (code, part 2b-i: the TV receives a config)
Goal: On the TV, Add configuration › Receive from phone or computer (TV18's first row) opens TV19. The
TV listens and shows:
- its code as a QR (the `glitchvpn://link/to-listener/…` form) under «Scan with your phone's camera»;
- the address and the six-character code, with the computer's line and the time it stays open.

A config sent from a phone or a computer goes on to step 2.2 (TV21) with its text. Nothing is added
until the person adds it there. When the code closes (time out, or three wrong codes), TV22 offers New
code, in focus.
Out of scope:
- sending from the TV (part 2b-ii);
- the phone's and the desktop's side (part 3a-i);
- Receive from TV on the phone (part 3b).
Domains: app-ui (the TV's add flow); data only for glue the listener lacks.
Contract: `LinkListener.receive` (part 1, `lib/data/net/device_link/link_listener.dart`) and the
invitation's writer (part 2a, `link_invitation.dart`). One mechanism:
- what arrives is text that enters the add flow exactly as a typed link does (TV20 to TV21), through the
  same parser and caps;
- the listening screen is one widget, which part 2b-ii reuses for sending.
Design: TV18, TV19, TV22 and TV21 (`design/cross-platform/flow-T.js`, `screens-tv-*.jsx`, K38 in
`kit-link.jsx`). The screen sits under Home with «Add configuration» in the strip; OK on it is Back and
closes the link. From part 1:
- a peer's name is shown in its own bidi isolate, on one clipped line with an ellipsis;
- a screen closes an open connection it leaves;
- whether the crypto stalls the UI on the stick is measured.

The pages win.
Copy: existing — `addConfig.tvReceiveFromPhone`, `deviceLink.*` (approved 2026-11-19). A string a frame
shows that the tree lacks is reported, not written.
Flows: on the stick with the phone, once part 3a-i is merged: the phone sends a made-up config to the
TV, the TV shows it at TV21, Add adds it; a wrong code three times closes the code; New code.
Done when:
- goldens of TV18 (with the row), TV19 and TV22 in the four themes, read;
- widget tests:
  - the listener opens on entry and closes on every way out (Back, the strip);
  - an arrival moves to TV21 with the text, and nothing is stored until Add;
  - New code opens a new listener with a new code;
  - a closed code shows TV22;
- `flutter analyze` clean; the tests `tool/areas.dart` names pass, `tv_arrows_test.dart` too;
  `--check` passes; the style-reviewer run; a security-reviewer before it merges (input over the
  network).
Base: oss at the commit that adds this card (the brief names it).

## Card (code, part 3a-i: Send to TV by address and code)
Goal: On the phone and the desktop, while step 1 of Add configuration's field is empty, a «Send to TV»
link at the right of its Supported formats line opens a step deeper (← to step 1). There the person
types the TV's address and code (the desktop always; the phone through «Enter address and code»), and
Connect opens the link. Then «To <TV>» lists the configs (SUBSCRIPTIONS with their server counts, MY
OWN SERVERS with their protocol). One is chosen and sent, and «Sent to <TV>» says what went with
«Press Add on the TV».
Out of scope: the phone's camera reading the TV's QR, and a `glitchvpn://link/…` link from outside
(part 3a-ii); Receive from TV (part 3b); the TV's side (part 2b-i).
Domains: app-ui (the add flow on the phone and both desktop shells); data (what a config sends: a
subscription's address, an own server's link).
Contract: `openLinkToSend` (part 1, `link_client.dart`); the connection's `peerName` and one `send`.
One mechanism: the step is one widget for the phone and the desktop. Its form keeps the values after a
failure. A failure sits on the field it concerns, never in a toast or a dialog:
- a wrong code: «Wrong code, N tries left» on Code;
- an expired code: «Code expired. Press New code on the TV» on Code;
- the TV not reached: «TV not reached» on Address, with «Both devices must be on the same network»
  under the fields.
Design: K38 (`kit-link.jsx`), K7's step 1 link, AS21–AS26 and AP16 (`flow-A.js`, the desktop's
drawer), and AM25 and AM26 on the phone with its fields as on the desktop. Send is disabled until one
config is chosen, and shows its loader while sending (AS23). The pages win.
Copy: existing `deviceLink.*` (approved 2026-11-19); report a missing string rather than writing one.
Flows: on the phone and on Windows against the TV once part 2b-i is merged; until then, the failures
against no TV (a made-up private address) and a closed port.
Done when:
- goldens of AS21–AS26, AP16, AM25 and AM26 in the four themes, read;
- widget tests:
  - the link appears only while the field is empty;
  - a wrong code, an expired code and an unreached TV each land on their field with the values kept;
  - Send is disabled with nothing chosen;
  - a subscription sends its address, and an own server its link;
  - the sent state;
  - leaving the step closes the connection;
- `flutter analyze` clean; the tests `tool/areas.dart` names pass; `--check` passes; the style-reviewer
  run; a security-reviewer before it merges (what leaves the device).
Built: until the camera part (3a-ii) the phone opens the form directly, as AM25 and AM26 draw its fields; with no configs at all «To TV» lists nothing and Send stays disabled.
Base: oss at the commit that adds this card (the brief names it).

## Part 2b-i merged, 2026-11-23

3aa203b3..a4b1b5f6: TV18's first row, «Receive from phone or computer», opens TV19.
- **Listening.** `TvLinkScreen` (`lib/core/ui/tv_link_screen.dart`) holds a `ListeningLink` (the
  interface beside `LinkListener`) through `configReceiverOpenerProvider`. It shows the
  `glitchvpn://link/to-listener/…` code under «Scan with your phone's camera», the address, the
  six-character code, the computer's line and the countdown. Only the countdown rebuilds each second.
- **When it closes.** The listener closes on every way out, the app's pause included; TV22 then waits
  with New code in focus.
- **An arrival.** Once an arrival settles, the screen stops showing the code. The caller answers with a
  sealed `LinkHandOff`, which the screen carries out only while it is still shown with the same
  generation. So nothing opens after the person has left, a routing link's import included (the flow
  holds the profile instead of handing it on from inside `load`).
- **What it opens.** A config goes to TV21 through `AddConfigFlow.load`, under the same reader and
  caps as a typed link, and nothing is stored before Add. A routing link returns to TV18 and opens the
  routing import, which asks for itself. A blank or unreadable payload shows TV22 with the unreadable
  reason, and an encrypted one shows `cryptUnsupported`.
- **The peer's name.** It is isolated and on one clipped line; an empty one leaves its line out.
- **History.** Every commit passes analyze and the areas check.

The whole suite passed (6175).
- Reviews:
  - security (Opus): one blocking finding (an arrival after Back opened TV21 with Add in focus), the
    background listening, then a re-check that found the routing hand-off's hole;
  - domain-reviewer (Opus, xhigh): the background listening (blocking), the screen ticking under TV21,
    a test that passed with its defect, a commit that did not compile;
  - style-reviewer: five blocking.
- Left: the short back label «Добавление» (`addConfig.titleShort`), waiting on the person's approval.
  TV19's «Receiving from» line and a TV with no LAN address go to the design.
- Cost: fullstack (Sonnet), stopped from outside mid-run and continued by a fresh agent, about 270k
  tokens together, about 64 tool calls, about 25 minutes; security-reviewer (Opus), about 185k, about 78
  calls over two passes, 14 minutes; domain-reviewer (Opus, xhigh), about 395k, 104 calls, 13 minutes;
  style-reviewer, about 113k, 12 calls, 3 minutes.

## Part 3a-i merged, 2026-11-23

0023c6fd..656c7e6b. While step 1 of Add configuration's field is empty, the phone and both desktop
shells offer «Send to TV». It opens a step with Address, Code and Connect, which stays disabled until
both read.
- **The link.** It opens before a config is chosen.
- **Failures.** Each sits on its field, and the values are kept:
  - a wrong code reads «Wrong code, N tries left», and the third reads as expired;
  - an expired code reads «Code expired. Press New code on the TV»;
  - a TV not reached reads «TV not reached», with «Same network on both devices» under the fields.
- **The list.** «To <TV>» lists SUBSCRIPTIONS (a subscription sends its address) and MY OWN SERVERS (an
  own server sends `sharedLinkOf`). Send is disabled with nothing chosen, and «Sent to <TV>» says what
  went.
- **Leaving.** Leaving at any point closes the link, and a TV that ends the link wipes the session's
  key.
- **The television** offers no Send to TV.

Both ends share one convention, written in `data.md`:
- the data layer has `ListeningLink` and `SendingLink` beside their classes, with `ListeningLinkOpener`
  and `SendingLinkOpener`;
- the feature layer has `ConfigReceiverOpener` and `ConfigSenderOpener` providers, and the parameters
  `openReceiver` and `openSender`;
- the fakes are in `test/support`.

Diagnostics and Send to TV share `RadioChoiceRow`. Every commit passes analyze and the areas check, and
the whole suite passed (6239).
- Reviews:
  - security (Opus), shared with part 2b-i: on this side, a name not clipped, a key not wiped, the third
    try's wording;
  - domain-reviewer (Opus, xhigh): one blocking finding (← with a field focused broke the phone's sheet)
    and fourteen in all;
  - style-reviewer three times, with six blocking in its second pass.
- Cost: fullstack (Sonnet), stopped from outside and continued by a fresh agent, about 235k tokens,
  about 122 tool calls over two rounds, about 30 minutes; fullstack (Sonnet, the alignment), about 187k,
  about 76 calls, about 38 minutes; domain-reviewer (Opus, xhigh), about 414k, 103 calls, 17 minutes;
  style-reviewer, about 216k over two passes.

## Walked live, phone to stick, 2026-11-23

qa, oss 656c7e6b, `io.github.glitchvpn.debug` on both. The stick's own Wi-Fi was failing, so it ran on
the phone's hotspot. Passed:
- the phone sent a made-up own server and the stick showed it at TV21; Add stored it, and Back stored
  nothing;
- three wrong codes read 2 tries left, then 1, then expired; the stick showed TV22, and New code gave a
  fresh code and port;
- an address where no host answers read «TV not reached» with the network line;
- a closed code reads expired, by design (`link_client.dart`: a refused connection is an expired code);
- Send to TV21 took under a second.

Failed:
- **The handshake freezes the stick's interface for 5.5–6 s** on every try, right or wrong: the
  countdown stops and input is lost. On the phone, Connect takes about 7 s. The crypto runs on the UI
  isolate (debug build).

Seen:
- with no LAN address, TV19 goes straight to TV22 «Connection closed» (no frame yet);
- the Russian title of TV19 and TV22 is cut at 1280×720 («Получить с телефона или компь…»);
- after a proven handshake the countdown restarts at 2:00.
- Cost: qa (Opus, medium), about 204k tokens, 147 tool calls, 30 minutes.

## Card (code, part 1b: the handshake off the UI isolate)
Goal: A device link's handshake and its crypto never stall the screen. The TV's countdown keeps ticking
and the remote keeps working while a phone connects; the phone's Connect shows its loader without a
freeze.
Out of scope: the protocol, its messages, the code and the deadlines (part 1 stands as reviewed); the
screens.
Domains: data (`lib/data/net/device_link/`: `cpace.dart`, `link_channel.dart`, the listener's and the
client's handshake).
Contract: none outside the folder; the `ListeningLink` and `SendingLink` seams keep their shape. One
mechanism: the heavy steps (X25519, the hash-to-curve, SHA-512, the AEAD of a large payload) run through
`Isolate.run`, as the geo pipeline and the process list already do. Sockets stay on the main isolate.
Keys never cross an isolate as a `String` or a log line; what crosses is bytes, wiped after use where
part 1 wipes them.
Design: none.
Copy: none.
Flows: on the stick with the phone, as the walk of 2026-11-23: the countdown polled through a handshake
ticks without a gap over 1 s; the time of Connect on the phone, on a debug and on a release build.
Done when:
- a test in which the handshake's crypto goes through the isolate runner (a seam in the folder's style)
  and the main isolate stays free: a timer on the main isolate fires on time while a handshake runs;
- part 1's tests all pass unchanged: wrong code, three tries, deadlines, the queue of two, wiping;
- `flutter analyze` clean; `test/data/net/device_link` and the tests `tool/areas.dart` names pass;
  `--check` passes; the style-reviewer run; a security-reviewer before it merges.
Base: oss at the commit that adds this card (the brief names it).

## Part 1b merged, 2026-11-23

dccd8240..42bd98c6: the device link's crypto runs through `Isolate.run`, and only the transcript build
and the sockets stay on the main isolate.
- **What moved.** The generator, the share, the shared key, the tags and the frames.
- **The seam.** `LinkComputation` in `link_isolate.dart` is `@visibleForTesting` at the public entry
  points.
- **Secrets.** A secret crosses only as a byte copy, through one helper (`runWithSecrets`), which wipes
  it on both sides however the runner ends.
- **Deadlines.** A worker's answer reaching a handshake whose caller stopped waiting changes nothing. The
  listener checks that the connection is still the one served after its derive step, after `verifyTag`
  and before it returns; the client checks its `_open` deadline after the last step. The session is
  wiped on every exit.
- **No LAN.** An isolate that cannot start reads as no LAN to listen on.

A test with a slow runner shows the main isolate's timer keeps firing (a 607 ms gap inline, under 120 ms
through the runner). Further tests count sessions left unwiped after a deadline lands on a late step.
- Security, three passes:
  - the first: one blocking finding (the deadline during `verifyTag` stretched the lifetime to the pause
    cap and left the proven session unwiped) and five lesser;
  - the second: two holes of the same kind at the last step;
  - the third: everything holds.
- Style: three blocking (a false comment, the copy-and-wipe written four times, a duplicated test
  helper).
- The whole suite passed (6244).
- Cost: domain-dev (Sonnet), about 172k tokens, about 73 tool calls over four rounds, about 20 minutes;
  security-reviewer (Opus), about 162k, about 44 calls over three passes, about 19 minutes;
  style-reviewer, about 68k, 11 calls, 2 minutes.

## Part 1b walked on the stick, 2026-11-23

qa, oss 42bd98c6, debug builds on the phone and the stick, both on home-wifi (a weak link: the phone's
ping to the stick 260–420 ms).
- **The freeze is gone.** Through every handshake, wrong code or right, the stick's countdown kept
  ticking and Marionette's polls answered with no gap over about 1 s (polls 0.45–0.95 s apart). One gap
  of 2.5 s came once as TV21 opened after a Send, not in the handshake, and did not repeat.
- **Connect is no faster.** On the phone it still takes 6–7 s to «To <stick>», and a wrong code takes
  8 s to its message. The handshake as a whole still takes that long; it no longer blocks the screen.
  Not split between the debug build, the round trips and the worker; a release build not measured.
- **Send.** Under a second to TV21, and Add stored it.
- **A false «TV not reached», once in seven** (B-0543): the client opens the connection and only then
  works out its share, while the listener drops a connection that sends nothing within 2 s.
- Cost: qa (Opus, medium), about the same as the first walk.

## Card (code, part 2b-ii: the TV sends a report, logs or connections)
Goal: On the TV, Send opens the link screen in the sending direction:
- on the diagnostics result (TV28), for the report;
- on Logs (TV32), for the log lines;
- on the Routing Inspector (TV36), for the connections.

The TV listens and shows its code as a QR (the `glitchvpn://link/from-listener/…` form) under «Scan with
your phone's camera», with the address, the code, the computer's line `chooseReceiveFromTv` and the time
it stays open (TV29). Logs and connections offer «Hide app names» (TV33): OK toggles it, and the code
stays the same. When a phone or a computer has received it, TV30 says it was sent.
Out of scope: the phone's and the desktop's side (part 3b); the camera (part 3a-ii).
Domains: app-ui (the TV's diagnostics, Logs, the Inspector).
Contract: `LinkListener.send` (part 1), through the `ListeningLink` seam and an opener provider, as part
2b-i's receive does. One mechanism:
- `TvLinkScreen` (part 2b-i) is the one listening screen, made to serve both directions, not copied;
- what is sent is what the phone's own Save or Share of the same thing writes: the report's file, the
  log text, the connections' export, with «Hide app names» applied as the phone applies it;
- an answer from a peer that proved the code is the only thing that sends.
Design: TV28, TV29, TV30, TV32, TV33 and TV36 (`design/cross-platform/flow-T.js`, `screens-tv-*.jsx`, K38
in `kit-link.jsx`). The strip names the screen it returns to. Leaving closes the listener; it closes on
pause too, as part 2b-i's does. A report never sent: Back from TV29 returns to the result, with no
discard dialog while the report stays on the TV's result. The pages win.
Copy: existing `deviceLink.*`, `diagnostics.*`, `logs.*`, `appNames.*`; a missing string is reported.
Flows: on the stick with the phone, once part 3b is merged.
Done when:
- goldens of TV29, TV30 and TV33 in the four themes, read;
- widget tests:
  - each Send opens the screen in the sending direction;
  - «Hide app names» changes what is sent and not the code;
  - the listener closes on every way out and on pause;
  - TV30 follows a received send;
  - nothing is sent to a peer that has not proved the code;
- `flutter analyze` clean; the tests `tool/areas.dart` names pass, `tv_arrows_test.dart` too; `--check`
  passes; the style-reviewer run; a security-reviewer before it merges (what leaves the device).
Base: oss at the commit that adds this card (the brief names it).

## Card (code, part 3b: Receive from TV on the phone and the desktop)
Goal: Settings › About gains «Receive from TV» under Support, on the phone and both desktop shells
(K20). It opens a container where the person types the TV's address and code, then Connect; the phone's
camera comes with part 3a-ii. Once the link opens, «Receiving from <TV>» shows a loader.
What arrives opens in its own container under «From <TV>»:
- a report as K28's step 3, «Diagnostics report», with Save and Share and no support link. Closing it
  before saving asks «Discard the report?»;
- logs or connections as K31's preview, titled «Logs» or «Connections», with Copy and Share and no «Hide
  app names» row.

Nothing is written to the device before Save, Copy or Share.
Out of scope: the camera (part 3a-ii); the TV's side (part 2b-ii).
Domains: app-ui (Settings › About; the received views); data only for glue.
Contract: `openLinkToReceive` (part 1), through a `ReceivingLink` interface beside its class and a
`ConfigReceiverOpener`-style provider, as `data.md`'s convention names both ends. One mechanism:
- the form is part 3a-i's step (Address, Code, Connect, the failures on their fields), not a copy;
- the report view is the diagnostics result's view;
- the logs and connections views are the existing previews.
Design: K20, K38, DS6–DS8, DP4 and DM6–DM9 (`design/cross-platform/flow-D.js`, `kit-link.jsx`); its
failures as flow A's. The pages win.
Copy: existing `deviceLink.*` and the views' own keys; a missing string is reported.
Flows: on the phone and on Windows against the stick, once part 2b-ii is merged.
Done when:
- goldens of DS6–DS8, DP4 and DM6–DM9 in the four themes, read;
- widget tests:
  - the row opens the form; the failures land on their fields;
  - a report, logs and connections each open their view with «From <TV>»;
  - closing an unsaved report asks;
  - nothing is written before Save, Copy or Share;
  - leaving closes the link;
- `flutter analyze` clean; the tests `tool/areas.dart` names pass; `--check` passes; the
  style-reviewer run; a security-reviewer before it merges (input over the network).
Base: oss at the commit that adds this card (the brief names it).

## Parts 2b-ii and 3b merged, 2026-11-24

62e9ea56..453a6e0b, 52 commits, brought in as one integration branch after a shared fix round.
- **The TV sends.** Send on a diagnostics result (TV28), on Logs and on the Inspector opens TV29 in the
  sending direction: the QR, the address, the code, the computer's line and the countdown. What leaves is
  what the phone's own Save or Share writes, fixed at the moment Send is pressed, and only to a peer that
  proved the code. TV30 follows a delivered send. Back from TV28 before a send asks «Discard the
  report?» (`ReportDiscardGuard`); after a delivered send it does not.
- **The phone and the desktop receive.** Settings › About › Receive from TV opens part 3a-i's form. A
  report opens as K28's step 3 under «From <TV>», with Save and Share and no support link, and closing it
  unsaved asks. Logs and connections open in K31's preview with Copy and Share.
- **What arrives is held to caps.** A received document is read through `readReceivedText` within
  `maximumDocumentLine` (4096, `untrusted_input.dart`) and `maximumDocumentText` (512 KiB,
  `received_document.dart`); the TV clips each line and drops the oldest lines to fit
  (`clippedToDocumentLimits`), so a full log of 2000 lines arrives whole. A received log line is typed
  apart from a redacted one (`SharedLogLine`: `RedactedLogLine`, `ReceivedLogLine`), and a report's log
  is clipped after redaction.
- **K31's preview draws lazily**, one line per row (`GlitchRecordPreview` on `GlitchFieldBox`), so 2000
  received lines scroll; `GlitchConfigPreview` is gone.
- **Strings:** `deviceLink.connectionLost` and `deviceLink.unreadableData`, approved by the person.

The whole suite passed (6603). Every commit passes analyze and the areas check.
- Reviews:
  - domain-reviewer of 2b-ii (Opus, xhigh): nothing blocking; the counter froze at Send and Back dropped
    an unsent report silently, both fixed;
  - domain-reviewer of 3b (Opus, xhigh): one blocking (the form's controllers disposed while the sheet
    still slid away);
  - security-reviewer (Opus): two freezes from an unbounded received document, closed by the caps and
    the lazy preview; a re-check of the caps; its re-review filed B-0547;
  - style-reviewer: four rounds, the last on the lazy preview, which filed B-0549.
- Filed: B-0540 (private), B-0547, B-0549.
- Cost:
  - builders: 2b-ii fullstack (Sonnet) 239k tokens, 93 calls, 19 minutes; 3b fullstack (Sonnet) 287k,
    134, 22; fix rounds (Sonnet) 306k, 116, 27 (data), 315k, 154, 27 (screens), 246k, 136, 27 (data and
    security), 117k, 48, 23 (screens), 114k, 35, 6 (redaction type and report clip), 144k, 70, 18
    (second style round), 164k, 54, 13 and 213k, 36, 12 (lazy preview);
  - reviewers: domain-reviewer 2b-ii 394k, 106, 16; domain-reviewer 3b 374k, 92, 13; security 168k, 59,
    10, then 220k, 35, 102 (a size probe hung for 90 minutes until stopped), re-check 114k, 42, 21;
    style 121k, 13, 2; 160k, 26, 3; 134k, 13, 5; 116k, 26, 3;
  - copywriter: 69k, 8, under a minute (draft); 87k, 27, 7 (six locales).

## Walked live, TV to phone and computer, 2026-11-24

qa (Opus, medium), oss 453a6e0b, `io.github.glitchvpn.debug` on the phone and the stick, the Windows app
from `tool/qa/main_marionette.dart`, all on the home Wi-Fi. Passed:
- **the report:** TV29 to the phone's «Receiving from example-pc», then «Diagnostics report / From
  example-pc» with Save and Share and no support link; TV30 «Sent to Redmi Note 10 Pro». The discard
  prompts asked where the card says and not after a delivered send or a Save. Save wrote the TV's report
  (959 bytes) to Download. About 11 s from Connect to «Receiving», 12.7 s to the report;
- **logs:** 2000 records at Debug arrived as lines 1–2000; flings and the scrollbar thumb reached the end
  with no stutter seen (frame times not measured); addresses and server names arrive as `<ip>` and
  `<proxy>`. 8.5–9.2 s to «Receiving», 11.5–12.1 s to the view;
- **connections:** 37 connections arrived as lines 1–37, with no «Hide app names» row; the toggle left
  the code and the address alone. Its effect could not be seen: the Source column was empty;
- **failures on the phone:** three wrong codes read 2 tries left, 1 left, then expired, and the stick
  showed expired; nothing at the address read «TV not reached» with the network line in 4.4 s; a code
  the stick closed read expired in 1.5 s; Back on the stick mid-transfer read «Connection lost. Try
  again»;
- **Send to TV:** a made-up own server reached TV21 in under 3 s; Back stored nothing;
- **Windows:** Settings › About › Receive from TV, then the stick's logs: the drawer with the lines, and
  Copy put all 2000 lines (239,163 characters) on the clipboard. 8.7 s to «Receiving», 11.4 s to the
  drawer;
- **no freeze on the stick** while it sent: polled every 0.93–1.41 s, the countdown fell one second per
  poll, and every key press registered.

Filed: B-0550 (Send to TV with no configs), B-0551 (no network reads «Connection closed»), B-0552 (the
Russian titles cut), B-0553 (the countdown jumps to 2:00), B-0554 (the `<ip>` gap); B-0520 took the
mistyped port that reads expired. Seen once and not reproduced: after a second diagnostics run TV28 had
no focus ring until an arrow was pressed. build_runner stalled twice in the walk's own tree; the merge
check's run on the same content finished clean, so it was not filed.
- Cost: qa (Opus, medium), 313k tokens, 261 tool calls, 71 minutes.

## Card (code, part 3a-ii: the camera and a link from outside)
Goal: On the phone, Send to TV and Receive from TV open on F20's camera, which reads the TV's QR, with
«Enter address and code» under it for the fields (AM24, DM6). A `glitchvpn://link/…` link from outside
(a phone's own camera, another app, a web page) opens Send to TV or Receive from TV by its direction, on
any shell, with the address and the code filled; nothing connects until the person taps Connect. The
client refuses this device's own addresses (B-0540). After a link from outside, «To <TV>» and «From
<TV>» show the address beside the TV's name, never the name alone.
Out of scope: the TV's screens; the protocol; the desktop's camera (it has none: a link from outside
fills its fields); TV58's server share.
Domains:
- data: `link_client.dart` refuses an address that is one of this device's interfaces, as it refuses
  loopback (B-0540).
- app-ui: the camera step in `send_to_tv_step.dart` and `receive_from_tv_panel.dart`; the routing of
  `IncomingDeviceLink` in `lib/app/os_link_listener.dart` (today an empty branch); the peer line with
  the address.
Contract: one mechanism. A scan and a link from outside both yield a `LinkInvitation`
(`link_invitation.dart`, read by `readLinkInvitation`, and from outside as `IncomingDeviceLink` in
`incoming_link.dart`), which fills the same `LinkFormController` (`link_form.dart`). The camera is F20's
(`glitch_camera_view.dart`, the scanner behind Add configuration's QR, `camera_qr_scanner.dart`). A scan
of the other direction's code reads `deviceLink.wrongDirection`.
Design: AM24 (Send to TV, the camera and «Enter address and code»), DM6 (Receive from TV, the same),
AM27 (after the camera, an expired code: `timer_off` in the camera's place, «Code expired», «Press New
code on the TV», «Scan again»), AM28 (after the camera, TV not reached: `lan` and the same words). The
address beside the name on AM25 and DM7 is not drawn: a designer draws it first.
Copy: the camera's strings exist (`enterAddressAndCode`, `codeExpired`, `pressNewCode`, `scanAgain`,
`tvNotReached`, `sameNetwork`, `wrongDirection`). The peer line with the address goes through the
copywriter if the drawing needs a new string.
Flows: on the phone with the stick:
- scan TV19's QR in Send to TV, and TV29's in Receive from TV;
- the phone's own camera on TV19's QR: record which cameras offer to open the link;
- `am start -d glitchvpn://link/…` opens the right screen, filled, with nothing connected;
- a stale code reads AM27; the other direction's code reads `wrongDirection`;
- the phone's own LAN address in a link is refused.
On Windows: a `glitchvpn://link/…` link opens the drawer filled.
Done when: goldens of AM24, AM27, AM28 and DM6 in the four themes, read; widget tests of a scan, a link
from outside per direction, the wrong direction and both failures after the camera; a test that the
client refuses its own interface addresses; `flutter analyze` clean; the areas' tests pass; `--check`
passes; a security-reviewer before it merges (a link from outside, an address rule).
Base: oss at the commit this card lands on.

## Part 3a-ii run A merged: the camera, 2026-11-24

68a6d078..6ea7eceb. Send to TV and Receive from TV open on F20's camera on the phone (AM24, DM6), with
«Enter address and code» to the fields; the desktop keeps the fields.
- **A scan** goes through `readLinkInvitation`, fills the same `LinkFormController` that typing fills, and
  connects (`LinkScanFlow`). A code of the other direction keeps the camera on with
  `deviceLink.wrongDirection` under it; text that is no TV code is ignored; a second scan while one
  connects is dropped.
- **After the camera** an expired code shows AM27 and a TV not reached AM28 in the camera's place, with
  «Scan again». Any other failure, and every failure of a link typed after a scan, stands on its field.
- **One camera.** `QrCamera` (state, permission, the joined opening, close) and `QrCameraView` are shared
  by Add configuration and the device link, and `LinkStateLayout` lays out the sent, receiving and failed
  states once. Which shell has a camera is one predicate, `ShellMode.hasCamera`. A second start while one
  opens joins it, so a resume during the permission dialog no longer starts the camera twice.
- **Not drawn on the pages:** the wrong-direction line (`bodyS` in `dangerFg` under the camera) goes to
  the design. AM28's hint is `deviceLink.sameNetwork`, as the form's: the pages' AS25 and AM28 still say
  «Both devices must be on the same network».

The whole suite passed (6637). Every commit passes analyze and the areas check.
- Reviews:
  - domain-reviewer (Opus, xhigh): one blocking (the icon test of shared glyphs failed), three to fix
    (a typed failure after a scan landed in the camera's place; the camera golden missing from the
    area's tests; the camera duplicated from Add configuration), one question for the person;
  - style-reviewer over the whole branch: nothing blocking, ten fixed (the camera predicate decided twice,
    the scan block repeated in both flows, a view asserted back with `!`, names).
- Waiting on the person: after a scan, a failure other than expired or not reached offers no way back to
  the camera (proposed: leave it; the screen opens on the camera again).
- Cost: domain-dev (Sonnet) 391k tokens, 106 calls, 17 minutes; domain-reviewer (Opus, xhigh) 362k, 68,
  12; fix rounds by a fresh domain-dev (Sonnet) 184k, 69, 20 and then 238k, 38, 13; style-reviewer 110k,
  10, 2.

## Decided, 2026-11-24 (the person)

- The TV's host stands under its name on «To <TV>», «From <TV>» and «Receiving from <TV>» (K38, AM25,
  DM7, DM8, DS7): approved as drawn.
- The TV's short back label «Добавление» (`addConfig.titleShort`) stays.
- After a scan, a failure other than an expired code or a TV not reached stays on the fields with no
  «Scan again»: the screen opens on the camera again.
- One design round once part 3a-ii merges: a TV with no network (B-0551), the moment a proven peer is
  served (B-0553), the cut title of the TV's sending screens (B-0552), the wrong-direction line under the
  camera, one wording for the network hint («Same network on both devices»), and a TV with no name.
- Send to TV with no configs: B-0550.

## Part 3a-ii run B merged: links from outside, 2026-11-24

19417a5a..ab0a4058, which makes part 3a-ii complete in code.
- **The address rule (B-0540).** The client refuses this device's own interface addresses, under the
  connection deadline.
- **A link from outside.** `glitchvpn://link/<direction>/<ip>:<port>/<code>` opens Send to TV or Receive
  from TV filled, on the phone and both desktop shells, with the camera closed and nothing connected
  until Connect. The television ignores it. One rule (`routeDeviceLink`,
  `device_link_steps.dart`):
  - an untouched step of the link's direction (on its camera or with empty fields, no link open)
    takes it;
  - while any device-link step is connecting, holds a link or has typed fields, the link is ignored and
    nothing closes;
  - otherwise it opens its step.
- **The input hold.** A step opened or filled from outside takes no pointer or key input for
  `sheetIn` plus 500 ms (`ExternalInputHold`), so a link timed against a tap cannot turn the tap into
  Connect. It covers the add stepper's confirmation of an incoming import too.
- **Names.** A device's name keeps at most two combining marks after each character.
- **The address under the name.** The TV's host stands under «To <TV>», «From <TV>» and «Receiving from
  <TV>» (K38, AM25, DM7, DM8, DS7, DP4), approved by the person.

The whole suite passed (6673). Every commit passes analyze and the areas check. The milestone's goldens
were all read: AM24, AM27, AM28 and DM6 in four themes by the coordinator, the 30 address-line images
by the domain reviewer.
- Reviews:
  - security-reviewer (Opus): nothing blocking; three to fix, all fixed and re-checked by probe:
    - a link that arrives just before a tap turned the tap meant for Add into Connect;
    - a link of the other direction covered a busy step;
    - combining marks in a TV's name drew over the host line;
    - and the interface list read outside the deadline. B-0555 (private) and B-0556 filed;
  - domain-reviewer (Opus, xhigh): nothing blocking; three to fix (a link of the other direction closed
    an open link, an untouched step dropped a same-direction link, the domain file untouched) and four
    nits, fixed.
- Left as they are: test helpers repeated across two test files, and `_Receiving`'s centred name over
  host, which K38 draws apart from `LinkPeerLine`.
- Cost: domain-dev (Sonnet) 190k tokens, 76 calls, 19 minutes, then its fix round 335k, 95, 40;
  security-reviewer (Opus) 155k, 54, 12, then a re-check 199k, 15, 5; domain-reviewer (Opus, xhigh)
  230k, 78, 13.

## Part 3a-ii walked live, 2026-11-24

qa (Opus, medium), oss c0a70dcf, `io.github.glitchvpn.debug` on the phone and the stick, the Windows app
from `tool/qa/main_marionette.dart`. Every step passed:
- **The phone's own addresses:** `NetworkInterface.list` works on Android 13 (MIUI). Every valid link
  reached the stick, and a link naming the phone's own 192.168.1.13 read «TV not reached» in 1.6 s with
  no connection.
- **The camera** opened Send to TV about 1.5 s after the tap, with «Enter address and code» under it.
  The permission prompt was not seen: the camera was already granted.
- **A link from outside** (`am start` with the package) opened Send to TV, and Receive from TV, filled
  with the camera closed, in under 3 s. Nothing connected until Connect, which reached «To example-pc»
  or «From example-pc» with 192.168.1.22 under the name in 7.4–9.9 s.
- **Over a busy step** a link of the other direction changed nothing, and Send still delivered. Over an
  untouched camera step a link filled the fields.
- **An expired code** read on the Code field. The TV ignored links in both directions.
- **Windows:** a link delivered by a second start of the debug `glitch.exe` opened Receive from TV, and
  Send to TV, in the drawer filled. Connect reached the TV in 6.3–6.5 s with the host under the name.
  «Receiving from» passed too fast to see there.

Filed: the code filled without its dash (into B-0556), build_runner stalling in the main checkout and
its ignored flag (B-0557). By the rule, a received report still open holds off a new link until it is
closed. The stick's own AmneziaWG server read unreachable in diagnostics, outside this card. Waiting on
the person: scanning TV19 and TV29 with the app's camera, the phone's system camera on TV19, AM27 and
the wrong-direction line after a scan, and the camera's first permission prompt.
- Cost: qa (Opus, medium), 222k tokens, 160 tool calls, 49 minutes.

## Design drawn and approved, 2026-11-24

3591b045, 20795079 (designer, Opus, 338k tokens, 73 calls, 10 minutes). Approved by the person:
- **TV69 and TV70, a TV with no network (B-0551):** TV22's card in the QR's place with `wifi_off`, «No
  network connection» and «Connect the TV to Wi-Fi or Ethernet» (RU «Нет подключения к сети»,
  «Подключите ТВ к Wi-Fi или Ethernet»), New code focused. `wifi_off` is not in the icon font yet.
- **TV71 and TV72, a proven peer being served (B-0553):** a card in the QR's square with the loader and
  «Receiving from <name>» or «Sending to <name>» (RU «Отправка на <name>», new), the address and code
  dimmed in place and the countdown's line empty.
- The person asked that the TV's instruction stop saying «on a computer», since a phone types the
  address and code too: asked as question 8 with the cut sending title (B-0552).

## Decided, 2026-11-24, second round (the person)

- **The TV's instruction and sending title say «another device»** (question 8): «In Glitch VPN on the
  other device, choose Send to TV and enter the address and code» (RU «В Glitch VPN на другом устройстве
  выберите «Отправить на ТВ» и введите адрес и код»), the same with Receive from TV, and the sending
  title «Send to another device» (RU «Отправить на другое устройство»), beside the receiving title
  «Получить с другого устройства». The short title fits at 1280×720, which closes B-0552 without a
  design round. TV18's row «Receive from phone or computer» stays.
- **A TV that sends no name reads «TV»** (AM31, DM11, 705e5f1b..20179b73), with its host under it once.
- **The pages say «Same network on both devices»** everywhere.
- **The wrong-direction line is redrawn** (AM30, DM10): the person wants a link button under the camera
  that goes to the right screen, «Go to …» (RU «Перейти в …»), not only a line saying what to choose.

## Decided, 2026-11-24, third round (the person)

- **One QR scanner.** The person asked why each flow has its own camera when a QR already says what it
  is, and the phone's own camera goes straight where the link leads. Decided:
  - the top bar's QR button opens one «Scan QR code» sheet, and what it reads goes through the same
    reader as a link from outside;
  - a config or subscription goes to Add configuration's confirmation, a TV code of either direction to
    Send to TV or Receive from TV connected at once, a routing profile to its import, and anything else
    reads «Not a Glitch code» under the camera;
  - each destination keeps its own button: the scanner stores and sends nothing;
  - Send to TV and Receive from TV open on their address and code, with a «Scan QR code» link to the
    same scanner, and Add configuration's camera becomes it too;
  - a code expired or a TV not reached after a scan shows in the scanner's camera place;
  - the wrong direction cannot happen any more, so AM30, DM10 and `deviceLink.wrongDirection` go;
  - a link from outside still waits for Connect.

  The «Go to …» button drawn for AM30 and DM10 is dropped unmerged.
- **A peer that sends no name** reads «Receiving from another device» / «Sending to another device»
  (RU «Получение с другого устройства», «Отправка на другое устройство») on TV71 and TV72.

## Scanner drawn and approved, 2026-11-24

Branch `worktree-agent-ab0accce43f07d488` (designer, Opus, about 394k tokens, 135 calls over two runs
split by a login outage, about 60 minutes), approved by the person:
- **AM8, the «Scan QR code» sheet** from the top bar: F20's camera, one reserved line under it, no
  buttons. AM32: «Not a Glitch code» (RU «Это не код Glitch», new) in danger-fg, the camera reading on.
  AM33: a TV code connecting in the camera's place, the loader, «Connecting» (RU «Подключение», new)
  and the host. AM27 and AM28 now stand in the camera's place with «Scan again»; AM9 and AM19 (access
  off, no camera) in the same sheet.
- **Routing:** the destination's sheet replaces the scanner, as from a link from outside, except that a
  scan connects without Connect. A scan of one server or a subscription never fills Add configuration's
  field; several servers go to step 2.1 as after a paste, as the pages say. A scanned TV code sends this
  device's name to that TV with no tap, since the scan connects (private addresses only, never this
  device's own).
- **AM24 and DM6** open on empty Address and Code with a «Scan QR code» link at the right of «Shown on
  the TV under the QR code»; AM34 is the scanner opened from a form, a step deeper with ←. Add
  configuration keeps its QR beside Paste, opening the same sheet.
- **Deleted:** AM30, DM10 and K38's camera step. `deviceLink.wrongDirection`, `enterAddressAndCode`
  and `addConfig.enterManually` are no longer drawn.
- **TV pages** carry «the other device», «Send to another device» and the nameless peer's wording.

## The one QR scanner merged, 2026-11-24

fb34bf40..82ba58ed, in two runs.
- **S1, the sheet.** The top bar's QR and K7's QR beside Paste open one «Scan QR code» sheet (AM8, AM34).
  What it reads goes through the one router `openIncomingLink` (`lib/app/incoming_link_router.dart`)
  that links from outside use, with one difference carried as `connectNow`: a scanned TV code connects
  in the sheet (AM33) and hands the linked flow over; a link from outside only fills and waits for
  Connect. A scan of several servers replaces Add configuration's field as Paste does; a link from
  outside fills it only when it is empty. «Not a Glitch code» (AM32); AM27 and AM28 in the camera's
  place. Leaving the sheet, from either entry, cancels a link it was opening. The add stepper's own
  camera and «Enter manually» are gone.
- **S2, the forms.** Send to TV and Receive from TV open on empty Address and Code with a «Scan QR code»
  link to the same sheet a step deeper (AM24, DM6). The per-step camera (`link_scan_flow.dart`,
  `link_entry.dart`), the wrong-direction code and its strings are deleted. A TV that sends no name
  reads «TV» with its host once (AM31, DM11). A step whose fields were typed in, or whose scanner is
  connecting, ignores a link from outside.

The whole suite passed (6754). Every commit passes analyze and the areas check.
- Reviews:
  - security-reviewer (Opus), five probe rounds:
    - S1: leaving the AM34 scanner did not stop its link, and two scans could orphan one (blocking, fixed);
    - the coordinator's own fix brief then let a link from outside replace typed text in Add's field
      (blocking, fixed: only a scan replaces);
    - a hand-over nobody took left a link open (fixed);
    - on S2 nothing blocking, and the hand-over exception narrowed to the step's own connecting scan;
  - domain-reviewer on S1 (Opus, xhigh): the same blocking leave defect, a dropped scan of several
    servers, K7's QR missing in the loading steps with goldens that should have moved, an unused string;
    the slide hand-over left as B-0558;
  - domain-reviewer on S2 (Opus, high): a typed step counted idle under its scanner, an outside link
    cancelling a connecting scan, an untested guard, goldens drawing focus where the frames do not;
    B-0560 filed.
- A scanned TV code sends this device's name to that TV with no tap, since the scan connects (private
  addresses only, never this device's own).
- Cost: copywriter (Sonnet) 71k tokens, 15 calls, 2 minutes; designer (Opus) about 394k, 135, about 60
  over two runs split by a login outage; design-system-sync 201k, 95, 7; S1 domain-dev (Sonnet) 501k,
  140, 24, fix rounds 405k, 120, 19 and 123k, 28, 9; S1 domain-reviewer 397k, 90, 13; security-reviewer
  128k, 27, 7, then re-checks of 154k, 5, 2; 167k, 6, 2; 214k, 14, 5; S2 domain-dev 497k, 139, 28, fix
  round 187k, 70, 14; S2 domain-reviewer 216k, 73, 12.

## The scanner walked live, 2026-11-24

qa (Opus, medium), oss 0d1a1140, the phone and Windows, the stick for its codes. Every step passed:
- the top bar's QR opens «Scan QR code» with the camera live and no buttons; K7's QR opens it a step
  deeper with ←, and stays, disabled, while a subscription fetches;
- Send to TV and Receive from TV open on empty fields with focus in Address and «Scan QR code» at the
  right; the link opens the scanner a step deeper and ← returns; TV19's code reached «To example-pc» in
  about 9 s, TV29's report arrived in 6.4 s;
- a `to-listener` link from outside fills Send to TV with nothing connected; a link of several servers
  over typed text leaves it, and fills an empty field; a typed Send to TV ignores links both ways;
- Windows shows no QR anywhere, and links from outside open the forms filled;
- twenty open-and-close cycles of the scanner left no exception and the camera released.

Filed: B-0561 (the Address field's letter keyboard). Not seen: «Receiving from» passed too fast. The
camera's own reads wait on the person: a TV's QR from the top bar and from each form, the system
camera, a config QR, a QR that is not Glitch's, leaving during «Connecting», the first permission
prompt.
- Cost: qa (Opus, medium), about 230k tokens, about 135 calls, 36 minutes.

