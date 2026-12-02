# B-0638: With motion on, the app redraws at 60 frames a second while nothing changes

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-02, the B-0620 walk on the phone (Redmi Note 10 Pro, profile build of f76add8df)
Related: B-0636, B-0620

## What happens

With Reduce motion off, the app draws about 60 frames a second even while disconnected and idle on Home:
the header's GLITCH logo animation repaints on every frame between its glitches. The process then takes
53–62 % of one core. Under Reduce motion the same screen draws no frames and takes about 5 %.

## What should happen

Between the logo's glitches nothing is drawn: an idle Home schedules a frame only when something on it
changes, as the connected comet's orbit does on its 33 ms timer.

## How to see it

Profile build on the phone, Reduce motion off, disconnected, Home open: read the frame rate from the app's
frame timeline and the process's CPU from `top`.

## Evidence

Profile build, frame timeline: disconnected with motion 60.1 frames/s, UI 1.82/2.69/3.29 ms and raster
4.62/7.73/8.75 ms (p50/p90/p99), CPU 53–62 %; connected with the comet's orbit 59.4 frames/s, CPU about 70 %;
connected under Reduce motion CPU 5.2–5.6 %. `dumpsys gfxinfo` counts no Flutter frames on this ROM.
The walk's notes and recordings: session scratchpad, `B-0620-qa`.

## Notes

The cause is inferred from the code, not bisected: the logo's animator ticks every frame. B-0636 (one glitch
painter) touches the same painting and may take this with it.
