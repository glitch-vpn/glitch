# B-0385: The subscription summary's buttons are secondary where K11 draws ghost icon buttons

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-11, the B-0375 build
Related: B-0375
Milestone: B-0401 (M9)

## What happens

`SubscriptionSummary` draws its pulse and other actions as `secondaryIcon` buttons; K11 draws them as F1
ghost icon buttons (`design/cross-platform/kit-servers.jsx` ~462-485, `IconBtn`). The own-servers head
beside it already draws ghost.

## What should happen

The summary's actions are ghost icon buttons, as K11 draws them.

## Done

2812e5b2: the summary used ringed `secondaryIcon` buttons 12 apart; K11 draws ghost `IconBtn`s 16 apart.
