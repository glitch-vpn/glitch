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
