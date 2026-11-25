# B-0575: The TV redraws its whole page every frame while nobody presses anything

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-25, profiling B-0567 on the Mi TV Stick (profile build)
Related: B-0567, B-0578

## What happens

On the stick, with the app on Home and nobody pressing anything, the raster thread draws about 200
frames in 12 s (about 17 a second), about 50 ms each, with about 600 `Canvas::saveLayer` and 5000
`ReactorGLES::Operation` spans per 400 frames. Every focus step then waits behind that 50 ms floor.
Suspected: the animated GLITCH wordmark or the mascot's idle animation repainting the page, with no
`RepaintBoundary` around it, or a `saveLayer` (opacity, shader mask) each frame.

## What should happen

At rest the TV draws nothing, or only the small area that animates, cheaply enough that a focus step
does not wait behind it. If an animation is meant to run at rest, the design says so, and it is drawn
without a full-page repaint.

## How to see it

A profile build on the stick, the VM timeline at idle (scripts in the B-0567 scratch folder), or
Flutter's repaint rainbow in a debug build.

## Done

Two things ran at rest: the lead column's wordmark (its glitch ticker never stops) and a focused
running name (`TvRunningText` asked for a frame through its 1 s and 1.5 s waits). On the stick, profile
build, 7 s of timeline with the focus on the first tile: before, 60 BeginFrame/s, 23 raster draws/s at
49.8 ms; after, 8.6 BeginFrame/s (frames only while the name slides), 3.7 raster draws/s at 50.6 ms, and
none in the waits. A tile whose name fits, and every other position tried, schedules none. The wordmark
now stands still on the TV (the design's only motion at rest is the focused mascot's frame cycle), and the
running name waits on timers.

Still 60 BeginFrame/s, 20 draws/s at 50 ms while the focus stands on the visor: the focused mascot's
frame cycle (K32 wants it) asks for every frame, and each costs a raster of the whole page, not of the
cycle's layers (B-0578).
Pinned by `test/features/home/tv/tv_home_idle_test.dart` and `tv_running_text_test.dart`.
