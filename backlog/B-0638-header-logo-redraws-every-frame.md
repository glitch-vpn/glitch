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
Goal: with motion on, the logo and the dog keep their continuous drift (the aberration and dance sines) and
their glitches exactly as now, and an idle Home costs a small part of a core: each frame is made cheap, not
skipped.
Out of scope: freezing or thinning the drift (the person refused it, q84); one glitch painter for every look
(B-0636); Power Comet's orbit.
Domains: app-ui — `lib/core/ui/glitch/glitch_animator.dart` (a `saveLayer` per channel layer per frame, the
channels blended with `plus`/`multiply` and erased with `dstOut`; a `RepaintBoundary` at line ~272) and
whatever else an idle Home redraws or rebuilds each frame.
Contract: none.
Design: none; the logo looks as now.
Copy: none.
Flows: the sections `dart run tool/areas.dart --files <changed files>` names.
Done when: a profile build on the phone, before and after, from the app's frame timeline: UI and raster
time per frame (p50/p90), what is repainted and rebuilt each frame, the number of save-layers per frame, and
the process's CPU idle on Home with motion on, disconnected, Glitch Dog and Power Comet; the goldens pass
unredrawn (the look does not change); `flutter analyze` clean; `tool/merge_task.dart <branch> --dry-run`
passes.
Base: oss at 76a64a023

## Decisions
q84 (2026-12-03): freezing the logo's drift between bursts is a visible change; the person asked to see it on the phone before choosing.
The person, 2026-12-03, after seeing it on the phone: no freezing between glitches; the drift stays, and the question is why plain sines cost half a core.

## Measured, 2026-12-03
Profile build on the phone, idle Home, disconnected, motion on, Power Comet, from the VM timeline: the
process takes 22–24 % of a core (the 53–62 % above did not reproduce), the raster thread about 15 %. The logo's
`RepaintBoundary` isolates it (one repaint a frame, UI p50 0.5–0.6 ms). Every frame re-rasters the whole scene
under Impeller GLES: 2.18 ms raster when the logo draws nothing, 3.09 ms with it; `saveLayer` is used only on
slice frames (about one in five). Tried: pre-tinted cached images (2.93 ms, no gain past the ±0.3 ms noise,
mascot golden moved 1.1 %); layer-free slices cut with `clipRect` (2.40–2.74 ms, the same, mascot golden moved
6.8 %); the drift stepped by a 33 ms timer between bursts, the ticker only during a slice or split (2.64 ms,
37.9 frames a second, raster thread about 10 %; it moves the live-wordmark goldens' logo pixels and
`glitch_wordmark_test`). The 30 Hz patch: session scratchpad `B-0638-perf/drift30.patch`. The traffic counters
were not stuck: they follow the core's stats stream (3.1 → 29 MB under a download); an idle tunnel holds them.

## Closed
2026-12-03, the person: no optimisation of the logo or the mascot. On the phone the system unloads the interface and draws nothing in the background, so the cost there is only while the app is on screen; the real cost is the desktop drawing while its window is hidden in the tray, which is B-0644. Nothing merged; the measurements above stay for reference.
