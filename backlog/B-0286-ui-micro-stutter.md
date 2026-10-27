# B-0286: The interface stutters slightly; profile it and find why

Domain: app-ui, platform
Kind: defect
Weight: gets in the way
Found: 2026-10-27, the person, using the app
Milestone: B-0072 (M6)

## What happens

The interface has small stutters (micro-jank) in ordinary use. Where and on which shell is not yet
narrowed down.

## What should happen

Profile a profile or release build (not debug: debug is slow by design) on the phone (d3c7fce1) and on
Windows with Flutter DevTools' performance view and `flutter run --profile --trace-skia` / the frame
timeline: home with the mascot animating, opening the picker and a provider, scrolling the server lists
and the advanced table, the add stepper, Settings, connect and disconnect. Name the frames over budget
(UI or raster thread), their cause (rebuilds of a large subtree on a ticker or a provider, layout of the
servers table, shader compilation on first use, image decode, work on the root isolate — the main thread
since Flutter 3.29 on Android — or an FFI call that waits), and fix the worst at their cause, each with
a measured before and after. Shader compilation jank is checked against Impeller (Android) first.

## Cases the person saw, 2026-10-27, on the phone

- When the keyboard comes up, the sheet rides up with it to sit on the keyboard, but the climb looks
  like 10 fps: the sheet follows the inset in steps, not smoothly.
- After a cold start, a tap on the server/country button shows no pressed state, and the picker sheet,
  instead of sliding up, appears whole about 1.5 s later — it reads as a freeze. The first open of the
  picker after a cold start is the one to trace (the first build of the sheet and its lists, a provider
  first read, a shader, an FFI call such as a ping on the main thread).

## Done, 2026-10-27

Measured on d3c7fce1 in a profile build installed over the debug one (a local, uncommitted build type
with the `.debug` suffix and debug signing), against the debug build the person runs:
- The first picker open after a cold start: profile handles the touch in 6–23 ms and draws the sheet's
  first frame 2–13 ms after the tap, whole by ~120 ms; only raster costs 26–36 ms for ~6 frames
  (first-use pipelines). Debug spends one 514 ms build frame on the sheet's first run under the JIT,
  with the touch handled 109 ms late — the missing pressed state and the late, whole sheet the person
  saw. Nothing in the app's code to fix.
- The keyboard climb: MIUI delivers the inset every ~17 ms and profile follows it at 60 fps; debug draws
  ~15 fps. f0906cab (rebased) stops rebuilding the page behind a sheet on every frame of the climb (the
  shell reads `viewPaddingOf`, one `_InsetAvoider` reads the inset): build+layout 4.8 → 3.6 ms a frame.
The idle raster on the home (~12 ms a frame with the mascot, Impeller on OpenGLES) is B-0298.
