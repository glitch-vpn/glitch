# B-0118: The server choice and its subscription summary

Domain: app-ui, data
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0071 (M5)
Depends on: B-0117, B-0007
Size: M

## What happens

Servers are listed under their provider's card on home.

## What should happen

K11: the usage bar, limit, expiry and refill (B-0007's K11 forms), Account, Support, refresh, ping,
«Updated at», and the payment-required and rejected lines (SS4, SM4).

## Evidence

2026-10-21, B-0106: `server_row.dart` is the old layout (a name row of 20 or 24 over a badge row), not K11's two lines.

2026-10-21, the review of B-0108: `home_screen.dart` `_serverMenu` and `_groupMenu` delete straight from the menu; F18 says a danger item opens an F13 dialog and nothing is deleted from the menu itself.

2026-10-21, the golden pass after the shared components: `subscription_card_ok`: the action row mixes 40 round buttons (refresh, ping) with 32 ones (account, support).

## Done

6ca9b01..583056e (flow S provider and server choice, B-0117): see the commits named on the board. Goldens server_selection_* in every shell, read against SS3/SS4/SM3/SM4. Not walked live.
