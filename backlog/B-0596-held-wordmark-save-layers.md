# B-0596: The held wordmark draws about four layers every time the page repaints

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-11-30, B-0578's measurement on the Mi TV Stick, oss at bb5a21ca
Related: B-0579, B-0578

## What happens

Under Reduce motion the GLITCH wordmark holds one frame of its glitch (K40), and nothing about it ever
changes. Impeller keeps no raster cache, so every frame the page repaints for anything else — the
comet, a focus step — draws the held frame again, at about four `saveLayer`s (its slices and colour
channels); the running wordmark averages about half a layer. On the stick, with the GPU loaded by eight
test comets, removing the wordmark alone brought 47.6 fps back to 59.

## What should happen

The held frame is drawn once and reused as an image while it holds, so a repaint of the page costs one
image draw for it.

## How to see it

B-0578's prototype and timeline method on the stick: a profile build, Home under Reduce motion, the
`saveLayer` count per frame with the wordmark held and removed.

## Notes

With the one real comet the stick already holds 60 fps (B-0578), so this is headroom, not a visible
defect.
