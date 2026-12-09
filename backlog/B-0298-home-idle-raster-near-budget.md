# B-0298: The home's idle raster takes most of a frame on the phone

Domain: app-ui, platform
Kind: debt
Weight: gets in the way
Found: 2026-10-27, B-0286's profiling on d3c7fce1
Related: B-0286
Milestone: B-0072 (M6)

## What happens

In a profile build on d3c7fce1 the home with the mascot animating rasterises in ~12 ms a frame (14 ms
in places), leaving ~4 ms of a 60 Hz frame, so any extra raster work drops one. Impeller falls back from
Vulkan to OpenGLES on this device (logcat). A debug run showed 6–7 ms, so the profile figure needs
confirming first.

## What should happen

Confirm the figure in profile; find what the mascot's frame costs (its layers, blur, opacity, saveLayer,
the glitch effect) on GLES and on Vulkan where a device has it, and bring the idle frame well under
budget, measured before and after.

## Card
Goal: The home's idle frame on the phone costs a small share of the frame budget, measured on d3c7fce1 in a profile build.
Out of scope: changing the design.
Domains: app-ui, platform.
Contract: none.
Design: the home frames as they are.
Copy: none.
Flows: from `dart run tool/areas.dart --files <changed>`.
Done when: the raster time per idle frame measured before and after on d3c7fce1 (profile build, DevTools timeline or `flutter run --profile` with frame timings), the cause named with evidence, the fix keeping the goldens unchanged or the moved ones looked at.
Base: oss at c30cdc7c
