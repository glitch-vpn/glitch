# B-0581: The device link's countdown ticks while its tickers are muted

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-11-26, the domain review of B-0577's run 2, `lib/core/ui/tv_link_screen.dart:744-777`
Related: B-0577, B-0575, B-0553

## What happens

`_Countdown` (the TV link's «Closes in m:ss») rebuilds once a second through its own `Timer.periodic`
whether or not its subtree's tickers are muted (`TickerMode`), so a route covering it still asks for a
frame every second. B-0577's `RecordingClock` ticks the same way but skips its rebuild under muted
tickers: two once-a-second tickers, written twice.

## What should happen

One once-a-second ticking widget, used by both, that rebuilds only while its tickers run.

## How to see it

Open TV22 (the TV's link code) and push a screen over it; the countdown still schedules a frame each
second.

## Notes

B-0577's run 2 fix shares the m:ss formatter and the clock seam between them; the ticker itself was
left here.
