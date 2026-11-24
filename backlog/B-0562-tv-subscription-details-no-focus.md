# B-0562: After adding a subscription on the TV, its details screen has no focus

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-24, the person, testing on the Mi TV Stick and the phone
Related: B-0469, B-0473

## What happens

After a subscription is added on the TV, the subscription's details screen opens with no focus ring anywhere. The remote's arrows do nothing; the screen's own back button cannot be reached. Only the remote's Back leaves it.

## What should happen

The details screen opens with the ring on its first focusable control (or its way back, as the frame says), and every control is reachable with the arrows.

## How to see it

The stick: Add configuration › a subscription link › Add. The details screen that follows.
