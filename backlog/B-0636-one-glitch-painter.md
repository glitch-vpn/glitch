# B-0636: The brand glitch is drawn two ways

Domain: app-ui
Kind: debt
Weight: gets in the way
Found: 2026-12-02, the B-0620 build
Related: B-0620, B-0634

## What happens

The logo and the connected Glitch Dog draw the brand's glitch (slices and pink/blue channel copies)
through `GlitchAnimator`, which rasterises SVG art with its own random state. Power Comet's connected idle
needed the same glitch over a vector painter, and B-0620 painted it inside `PowerCometLook` from the
design's `GLITCH_STEPS`, because `GlitchAnimator` cannot take a vector face. Two ways now draw one look.

## What should happen

One glitch painter takes the steps (slices, shifts, channel offsets) and any face — rasterised art or a
painter — so the logo, the dog, Power Comet and the seasonal looks to come share it, as tables share one
widget (B-0634).
