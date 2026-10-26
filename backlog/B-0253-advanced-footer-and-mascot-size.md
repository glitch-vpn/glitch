# B-0253: The advanced home lacks its subscriptions footer and draws the mascot at the simple size

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the build of B-0119/B-0120 (SP1, SP2)
Related: B-0116, B-0119, B-0252
Milestone: B-0071 (M5)

## What happens

- SP1/SP2 draw a footer under the details column listing the subscriptions («Subscriptions», «$n more»,
  «Manage all», «nothing running low»; the strings exist under `statusBar.*`); the advanced home draws
  none.
- The advanced home's mascot is 217 wide where the pages draw 151.9: `ConnectButton` takes no size.

## What should happen

The footer as SP1/SP2 draw it, and `ConnectButton` sized by its slot, with the goldens that move.

## Done

da0bea4, ab35d80, a0f74e6: `ConnectButton.mascotWidth` (the advanced home passes 151.9); the subscriptions footer under the details column (running low first, three rows, «$n more», «nothing running low» for the hidden ones, Manage all opening the provider choice), sharing `SubscriptionInfo` and `ChevronTextButton` with the K4 bar. Open for the design: the K4 bar greys calm figures while the footer paints them in the bar's tone, as the pages draw each.
