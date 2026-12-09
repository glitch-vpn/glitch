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

## Card (code)
Goal: a tap (OK on the TV) on Connect while it connects stops the attempt on every look; a screen reader
hears «Cancel connection» then; Back on the TV goes one level up as always.
Out of scope: Play's glyph morph (B-0619's code card, built beside this one: it owns the glyph's painting in
`play_button.dart`; this card owns the press and the label there).
Domains: app-ui — `ConnectButton` stops dropping the press and zeroing hover and press while busy, and
hands it to `HomeController.pressConnect`, which already takes a press while connecting to `disconnect()`;
each look's semantics label while connecting is `semantics.cancelConnection` (reconnecting keeps
`semantics.disconnect`); `tv_home.dart`: OK on Connect stops, Back unchanged. vpn: check that a stop
mid-handshake leaves no half-up tunnel (`live_session.dart`, `docs/map/vpn.md`), with a test if one is missing.
Contract: `HomeController.pressConnect`.
Design: K9 (the grid and its screen-reader table), SS31/SM45 (mascot), SS32/SM46 (Power Comet), LS12/LM26
(Play), TV3, TV88, TV115, TV126, TV127, F4's connecting row; K32's rule. Approved 2026-12-03.
Copy: `semantics.cancelConnection` (merged).
Flows: the connect flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: widget tests show a tap while connecting calls the stop on each look and on the TV's OK, the
label while connecting and while reconnecting, Back on the TV unchanged; goldens the design moved redrawn
and read; `flutter analyze` clean; `tool/merge_task.dart <branch> --dry-run --goldens` passes; walked on
the phone and the stick (connect, tap or OK before it connects: it stops; no tunnel left up).
Base: oss at the commit this card lands on

## Done
eb9539ab1 (design), f45eb2493 (copy), 77cb8e62a, 9b11706b5 — Connect takes a press while it connects on every look and hands it to `pressConnect`, which stops the attempt; only disconnecting takes no press; a screen reader hears «Cancel connection»; OK on the TV stops through the same button and Back is unchanged. A stop mid-handshake clears the recorded connection and a late return does not restore it (tested against a fake core that abandons a start).

## Cost
- designer, Opus: two rounds (the states and the answers), 317k and 211k tokens.
- copywriter, Sonnet: 71k tokens, 10 tool calls, 1 min.
- fullstack, Sonnet: 176k tokens, 76 tool calls, 31 min; no review findings (the coordinator read the 20-line code diff).

## Walked
2026-12-03, phone and stick: a tap (OK on the TV) while connecting stops the attempt on Glitch Dog, Power Comet and Play, no VPN left up; Back on the TV opens the exit dialog and the connect carries on. The dialog lacked «The VPN stays on.» while connecting, against TV127: f64122970.
