# B-0601: On the phone the app theme's swatches are spread across the row

Domain: design, app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-30, the person, Settings › Interface › App theme on the phone
Related: B-0579

## What happens

On the phone, Settings › Interface › App theme lays its four theme swatches out with the space between
them stretched to the row's full width (K14's phone INTERFACE group, NM1 and its kin), so they read as
four separate controls rather than one choice.

## What should happen

The person, 2026-11-30: the swatches stand next to each other, at the group's usual gap, not spread
across the row. The desktop and the TV already keep them together.

## How to see it

The phone, Settings › Interface; the design's NM1.

## The person on the design, 2026-11-30

Approved (q38) as drawn in d99bc110: the swatches 12 apart from the row's start under the label.

## Done

e90cc5d7. On the phone the four swatches stand 12 apart from the row's start under App theme; the
desktop and the TV are unchanged. The whole suite passed at the merge (7197 tests).

## Cost

Part of the B-0599 batch: one designer item and one builder commit.
