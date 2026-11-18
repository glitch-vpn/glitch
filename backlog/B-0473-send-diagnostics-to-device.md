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
Base: oss at 1bb217d1.

## The protocol, researched 2026-11-18

Read from the code and the docs; nothing was run live.

- **Where.** In the core, in Go, exposed through the plugin's string-in, string-out calls
  (`_callJsonExportSync`, no ffigen run), and run in the calling process as `OpenLinkRelay` is (core
  `main.go`), never in the Windows service. The app has no PAKE on pub.dev and only hashes in
  `crypto`; the core already has `golang.org/x/crypto` and the standard library's audited ECDH, HKDF,
  HMAC and SHA-2. Both ends ship the same core, so the protocol exists in one place. Go's
  `net.Interfaces` fails on Android 11+ (golang/go#40569): the app passes the address to bind.
- **One handshake for both paths: CPace** (CPACE-RISTR255-SHA512, draft-irtf-cfrg-cpace-21, with the
  RFC Editor), then the payload as one ChaCha20-Poly1305 frame. Noise NNpsk0 keyed from a typed code
  of about 40 bits lets anyone who sees the first message try every code offline; CPace makes every
  guess online, so three tries close it. The QR then carries the address, the port and the same code,
  and a separate 256-bit key adds nothing. New dependencies: `github.com/gtank/ristretto255` v0.2.0 and
  `filippo.io/edwards25519` (both BSD-3-Clause, no network code). No audited CPace exists in Go:
  `filippo.io/cpace` follows draft-01 and calls itself experimental; `github.com/mendsec/cpace` v0.1.0
  (Apache-2.0) follows draft-21, unaudited, no importers. Our own is about 150 lines, checked against
  the draft's test vectors.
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
