# B-0569: A subscription's options menu on the TV draws its border over the focus ring

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-24, the person, testing on the Mi TV Stick and the phone
Related: B-0469, B-0473

## What happens

In a subscription's options on the TV (long OK), the floating menu's border is drawn over the focused item's ring.

## What should happen

The focused item's ring is drawn whole, above the menu's border.

## How to see it

The stick: Home › long OK on a subscription › arrow through the items.

## Done

`75d810f6`: the panel's border was a foreground decoration over the ring; it now lies under it. Test: `glitch_options_menu_test.dart`, a pixel on the border. Goldens redrawn: `glitch_menu_states`, TV51, TV55.
