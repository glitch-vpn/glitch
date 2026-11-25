# B-0570: Fast focus moves in the TV's pill leave a trail

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-24, the person, testing on the Mi TV Stick and the phone
Related: B-0469, B-0473

## What happens

Moving the focus quickly from right to left in the TV's segmented pill, the ring has not faded when the item has already narrowed, which leaves a visible trail.

## What should happen

The ring and the item's width move together, whatever the speed.

## How to see it

The stick: a pill (for one Home's group switch), press left several times quickly.

## Done

`4fe9237f`: the ring was an overlay laid out a frame after the item, which changes width with the focus; the pill now draws the ring as part of the item. Test: `tv_navigation_pill_test.dart`, one frame after each move.
