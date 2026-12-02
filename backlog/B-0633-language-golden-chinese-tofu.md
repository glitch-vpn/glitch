# B-0633: The Language goldens draw Chinese as boxes

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-12-02, the golden pass of B-0618's batch
Related: none

## What happens

Every golden that shows the Language list draws its sixth entry, 中文, as tofu boxes: the golden harness
loads no font with CJK glyphs. The old images have it too, so a defect in that row would pass unseen.

## What should happen

The harness loads a font that covers the six locales' names, so the Language goldens draw 中文 as the app
does on a device.
