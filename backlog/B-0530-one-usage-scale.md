# B-0530: K4's traffic bar is drawn three ways, and a nearly spent allowance reads calm in two

Domain: app-ui
Kind: debt
Weight: gets in the way
Found: 2026-11-23, a review of duplicated mechanisms, weighed against the next changes on the board
Related: B-0527

## What happens

`lib/core/ui/subscription_status_bar.dart:252-259, 288-311`, `lib/features/home/presentation/subscription_summary.dart:180-199` and `lib/features/home/presentation/tv/tv_pane_head.dart:153-172` each draw K4's bar and figures. Only `SubscriptionInfo` follows K4 for a nearly spent allowance (`warning-fg`, 0f75e0c2); the summary and the TV head colour the figures by «exhausted» alone. The design digest names both as K4's.

## What should happen

One widget for the bar, its figures and their colour, used in all three.

## Notes

The next changes that hit both copies: the tablet takes K33's head (B-0477, B-0478). 3 files, about −30 lines; goldens of a nearly spent fixture move.
