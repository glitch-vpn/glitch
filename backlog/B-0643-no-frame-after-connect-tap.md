# B-0643: After a tap on Connect the app draws no frame for about 200 ms

Domain: app-ui, vpn
Kind: defect
Weight: gets in the way
Found: 2026-12-03, the B-0610/B-0619 walk on the phone (debug build of d4d002e89)
Related: B-0619, B-0610, B-0638

## What happens

On the phone, after a tap on Play (and likely every Connect look), the app draws no frame for 170–220 ms, so
Play's 200 ms morph between play and stop is never seen at normal speed: the glyph jumps. Slowed ten times
through the VM service the morph shows as drawn. Seen on a debug build only.

## What should happen

A tap answers on the next frame and the morph plays through; whatever the connect starts runs off the frame.

## How to see it

Phone, Home style List, tap Play and record the screen (`screenrecord`), read the frames after the tap; then
the same on a profile build.

## Notes

First check a profile build: debug's JIT and assertions may account for it. If it holds, find what the tap
runs on the UI isolate before the next frame (the connect's start, a database write, a platform call awaited
synchronously).

## Closed
2026-12-03, debug only: on a profile build the first frame comes 4–29 ms after the tap (debug 2–49 ms, then JIT frames of 72–193 ms, which were the gap). What remains is the core's timing, not the frame: Play's morph starts on the core's `connecting`, 40–86 ms after the tap (the plugin is called at +32–73 ms, mostly after `_prepareGeo`), and on a disconnect the glyph waits for `disconnected`, about 160 ms (`disconnecting` arrives at +16 ms). An optimistic phase before the core reports was not taken: the app shows the tunnel's real state. Measurements: session scratchpad `B-0643-fullstack`.
