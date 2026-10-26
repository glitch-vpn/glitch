# B-0237: The desktop home stays centred under an open drawer instead of moving into the strip beside it

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-10-26, the golden read of the add stepper (B-0112), AS1-AS7
Related: B-0112
Milestone: B-0070 (M4)

## What happens

With the add drawer open on the desktop, the home keeps its full-width layout under the scrim, so the
empty home's button shows clipped at the drawer's edge.

## What should happen

The pages draw the home squeezed into the strip left of the drawer, its button hidden there (AS1-AS7,
AP1-AP6, `kit-shell.jsx` SimpleHome/AdvancedHome with a drawer). The shell gives the page body the width
the drawer leaves.

## How to see it

`flutter test test/golden/add_stepper_golden_test.dart`, the AS frames, beside the page's AS frames.

## Done

e332b02..3451b01: while a drawer is open the simple desktop lays its body out in the strip the drawer
leaves, and the empty home hides its button there (AS1-AS7). The advanced home stays whole, as AP1
draws it. Every drawer reports itself through `ContainerRegions`, read by one `ContainerOpenBuilder`.
Not walked live.
