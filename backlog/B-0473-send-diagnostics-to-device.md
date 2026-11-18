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
