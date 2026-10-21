# B-0092: Every engine's log line arrives with its real level

Domain: vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0068 (M2)
Depends on: nothing
Size: M
Lands in: libglitchcore, then a new ref here

## What happens

The core guesses a line's level from words in it, and AmneziaWG's device log never reaches the host.

## What should happen

The level comes from each engine's own severity (xray's log handler, mihomo's level, AmneziaWG's device
logger routed into the one sink); the payload keeps its shape.

## Done

core main 7a7ff3c: Every engine's line goes through one `emitLog` with the engine's own level; AmneziaWG's device logger reaches the sink, rate-limited. Reviewed per commit by the core's own safety and style reviewers.
