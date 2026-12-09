# B-0531: A server list keeps its order under the user two ways, and the tablet would get neither

Domain: app-ui
Kind: debt
Weight: gets in the way
Found: 2026-11-23, a review of duplicated mechanisms, weighed against the next changes on the board
Related: B-0527

## What happens

`lib/features/home/presentation/held_server_order.dart:21-77` (`HeldServerOrder`, the phone's lists and the table) and `lib/features/home/presentation/tv/tv_home.dart:160-163, 311-327, 353` each remember the order a list was drawn in and keep it, with new servers after, while it is held — flow S step 18's rule that a row does not move under the user when a ping lands. 18a89bf4 unified the table and the phone the day after the TV got its own copy (c78ae8e2). Only the trigger differs: a server's ping on phone and desktop, the focus in the list on the TV.

## What should happen

One small order-holding class; the phone's mixin drives it from the ping, TV Home from the focus, the tablet from both.

## Notes

The next changes that hit both copies: the tablet uses TV Home's parts by touch (B-0477), with no focus, so the TV's copy never holds and rows would jump under a finger. 2 files and a test, about −20 lines.
