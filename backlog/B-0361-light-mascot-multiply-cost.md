# B-0361: The animated mascot in a light theme costs several times its dark cost on the phone

Domain: app-ui, platform
Kind: debt
Weight: gets in the way
Found: 2026-11-06, the B-0298 measurement on d3c7fce1 (Impeller on GLES)
Related: B-0298, B-0052

## What happens

With the mascot animating in a light theme, a stacked probe measured about 7.3 ms per copy against about
2 ms in dark. Its chromatic layers use `BlendMode.multiply`, an advanced blend on GLES; suspected, not
proved. A Porter-Duff swap is not safe (`modulate` zeroes transparent pixels).

## What should happen

The animated mascot in a light theme costs about what it costs in dark, measured the same way (B-0298's
stacked profile probe).
