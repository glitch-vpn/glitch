# B-0610: A tap on Connect while it connects stops the attempt

Domain: design, app-ui, vpn
Kind: change
Weight: gets in the way
Found: 2026-12-01, the person (q53), while the Play button of Home with Play was drawn
Related: B-0605, B-0597, B-0599

## What happens

While a connect is under way, Connect (the mascot, the Orbit) takes no tap: `ConnectButton` drops the press
and zeroes hover and press while `busy`. On the TV, OK is blocked and Back cancels (K32).

## What should happen

The person, 2026-12-01: a tap on Connect while it connects stops the attempt, on every Connect look: the
mascot, the Orbit and Home with Play's button, which shows Stop then (K42). The app behaves one way
everywhere. On the TV, OK on Connect stops it as well.

## How to see it

Tap Connect, then tap it again before it connects.

## Notes

Design first: K9's and K40's connecting states take hover, press and focus, and say what a screen reader
hears. Then the code: `ConnectButton` and the phase it reads, and what stopping does to the core's attempt
(`live_session.dart`, `docs/map/vpn.md`): a stop mid-handshake must leave no half-up tunnel.

## Found, 2026-12-01

The TV's Back does not cancel a connect today, though K32 says it does: `tv_home.dart` `_back()` only climbs
the focus chain and asks to exit. The one path that stops an attempt is `HomeController.disconnect()`, which
`pressConnect` now takes while connecting (B-0605's Play button). The mascot and the Orbit still drop the
press while busy; this card opens them, and settles what Back does on the TV.

## Card
Goal: a tap on Connect while it connects stops the attempt, on every Connect look (Glitch Dog, Power
Comet, Play), and OK does the same on the TV; the app behaves one way everywhere.
Out of scope: Play's glyph morph (B-0619, drawn in the same design round); what the core does beyond the
stop `HomeController.disconnect()` already sends.
Domains: design first — K9 (the mascot's status), K40 (Power Comet) and K42 (Play) draw their connecting
state taking hover, press and focus, and say what a screen reader hears; K32 settles what Back does on the
TV while connecting. Then app-ui (`ConnectButton` stops dropping the press while busy; `tv_home.dart`
Back) on a card of its own after the design is approved; vpn only to check a stop mid-handshake leaves no
half-up tunnel (`live_session.dart`, `docs/map/vpn.md`).
Contract: `HomeController.pressConnect`, which already takes a press while connecting to `disconnect()`.
Design: K9, K40, K42, K32; the person approves the new states.
Copy: a screen reader's label for Connect while connecting (the copywriter, after the design).
Flows: the connect flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when (design): the frames exist with their rules, the design index regenerated, a live page if the
states move.
Base: oss at the commit this card lands on

## Decisions
The person, 2026-12-03: q80 — the mascot keeps its loader while connecting and a tap stops the attempt with no word on the visor (CANCEL not drawn); q81 — a screen reader hears «Cancel connection» / «Отменить подключение» while connecting on every look, «Disconnect» / «Отключить» while reconnecting; q82 — on the TV, OK on Connect stops the attempt and Back goes one level up as always (from the mascot, the exit dialog with «The VPN stays on.»).
