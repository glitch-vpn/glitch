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

## Card
Goal: with motion on, an idle screen draws no frames between the brand glitch's bursts; the glitch looks
and times as it does now.
Out of scope: one glitch painter for every look (B-0636); Power Comet's own orbit timer.
Domains: app-ui — `lib/core/ui/glitch/glitch_animator.dart`, whose `Ticker` runs on every frame; the
wordmark (`lib/app/shell/glitch_wordmark.dart`) and the mascot (`mascot_look.dart`) take it unchanged.
Contract: none. The fix is inside `GlitchAnimator` (the ticker runs only during a burst, a timer waits
between), not a second animator.
Design: none; the glitch's steps and spacing stay as drawn.
Copy: none.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: a widget test shows no frame scheduled between bursts and a burst still drawn when due; the
named tests and goldens pass unredrawn; `flutter analyze` clean; `tool/merge_task.dart <branch> --dry-run`
passes; measured on the phone (profile build, `android-device` says how): an idle disconnected Home with
motion on draws next to no frames between glitches and its CPU falls toward the Reduce motion figure.
Base: oss at the commit this card lands on

## Decisions
q84 (2026-12-03): freezing the logo's drift between bursts is a visible change; the person asked to see it on the phone before choosing.
