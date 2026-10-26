# B-0247: An unlimited subscription shows its traffic limit as 0 B

Domain: app-ui, data
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the app walk on plugin v0.2.1, an unlimited subscription
Related: B-0239, B-0112

## What happens

The add stepper's summary reads «Лимит трафика 0 B» and the subscription's card «Лимит: 0 B / ∞» for
a subscription whose `subscription-userinfo` reports no limit (`total=0`).

## What should happen

A limit of 0 means none: the summary leaves the fact out (as it does for one the provider did not
report) and the card shows the used traffic without a limit, as the pages draw an unlimited plan.

## Done

927e25a..b63c0d5 (flow S provider and server choice, B-0117): see the commits named on the board. Goldens server_selection_* in every shell, read against SS3/SS4/SM3/SM4. Not walked live.
