# B-0536: The debug build on the TV stick used about 37 % CPU on an idle Home for hours

Domain: app-ui, platform
Kind: defect
Weight: gets in the way
Found: 2026-11-23, the walk of oss on the phone and the stick
Related: B-0361, B-0469

## What happens

Before the walk of 2026-11-23 updated it, the stick's `io.github.glitchvpn.debug` sat at about 37 % CPU with 207 min of CPU time on an idle Home (the Mali-450 stick, 1 GB of RAM).

## What should happen

An idle Home costs next to nothing on the stick: nothing animates or polls while nothing changes.

## Notes

Not re-checked on the current build (the marquee and the overlay came after). Measure with `top` or `dumpsys cpuinfo` on an idle Home for a few minutes, on the debug and on a release build; then find what runs (an animation that never stops, a ticker, a poll). B-0361 records the mascot's cost in a light theme.
