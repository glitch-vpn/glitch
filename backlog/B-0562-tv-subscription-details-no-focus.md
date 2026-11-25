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

## Done

`92966b5b`: on a device the step drew a loader first, since the details arrive after it; Done took the focus under the loader, and the details then pushed it below the viewport with nothing scrolling it into view, so no ring was on screen. The focused stop is now brought into view when the details arrive (TV63's arrival hook, shared). The step also stands on the TV63 blocks, each a ringed stop, instead of the phone's body, whose segments draw no ring, and its title is K7's «Subscription added». Tests: `tv_add_config_test.dart`, details released after step 4 appears leave Done on screen with its ring, and the added step walked by the arrows.
