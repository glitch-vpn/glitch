# B-0658: Home's subscription line counts its dates from the moment Home was first built

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-04, the B-0651 (d) centre review, `lib/core/time/clock.dart:18`, `lib/features/home/application/subscription_status.dart:69`
Related: B-0651

## What happens
`currentMomentProvider` reads the clock once when it is built and never again. Home's status bar watches it
through `statusBarMomentProvider` for as long as Home lives, so the subscription line («Expires in 3 days»,
the refill and deadline dates, `lib/core/format/deadline.dart`) is counted from the moment Home first built.
An app left open for days keeps saying the same number of days, and crosses an expiry without noticing.

## What should happen
The line counts from the present: at least when the day turns and when the app returns to the screen.

## How to see it
In a test: pump Home with a subscription that expires in three days, advance `clockProvider` by two days
without rebuilding Home, and read the line: it still says three days. Live: leave the desktop app open across
midnight.

## Evidence
The centre had the same freeze and takes a fresh moment each time it opens (B-0651 (d)).

## Notes
A provider that ticks (once a minute, or at the next day's turn and on resume) would fix every reader, but a
periodic timer in tests keeps `pumpAndSettle` from settling (the `goldens` skill's traps): the tick should come
from the clock the tests already override, or be driven by the app lifecycle and the day's turn.
