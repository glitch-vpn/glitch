# B-0553: While a proven peer is served, the TV's countdown jumps back to 2:00

Domain: app-ui, design
Kind: defect
Weight: cosmetic
Found: 2026-11-23, the walk of B-0473 phone to stick; again 2026-11-24 at oss dfca8321
Related: B-0473

## What happens

On TV19 and TV29, once the phone or the computer proves the code, «Closes in 1:42» jumps to «Closes in
2:00» and stays there until TV30 or TV21 follows. The listener is right to pause its lifetime while it
serves a proven peer: `closesAt` then names the transfer's end (`link_listener.dart`, `_peerProven`,
capped by `_maximumPausedTime`), and the screen's `_Countdown` (`lib/core/ui/tv_link_screen.dart`)
draws whatever `closesAt` says. So the TV shows a fresh two minutes at the moment it is busy.

## What should happen

While a proven peer is served the TV shows that it is receiving from or sending to that device, not a
countdown. The pages have no frame for that moment: TV19's «Receiving from» line was left for the
design when part 2b-i merged, and TV29 needs the same.

## How to see it

The stick on TV29 after a diagnostics run, the phone at Settings › About › Receive from TV; Connect.
Watch the TV's countdown as the phone connects.
