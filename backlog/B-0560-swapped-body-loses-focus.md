# B-0560: A body swapped inside an open container gets no initial focus

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-24, the domain review of B-0473's scanner run S2
Related: B-0473

## What happens

`GlitchInitialFocus` focuses its target only when it mounts. When a container's body is swapped while
it stays open, the new body gets no initial focus and the focus falls to the fallback node. Add
configuration's step-1 config field is focused when Add configuration opens, but not after ← from its
own scanner (AM34) or after ← from Send to TV. `LinkForm` works around this by requesting focus after
its first frame.

## What should happen

A swapped-in body takes its initial focus as a freshly opened one does, through one mechanism rather
than a request in each body.

## How to see it

Phone: Add configuration, tap QR beside Paste, then ←. The field is not focused and the keyboard does
not come up. The review's probes P8 and P9.
