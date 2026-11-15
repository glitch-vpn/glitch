# B-0455: The advanced subscription panel cuts a short expiry line

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-15, the B-0410 walk at a99ea598 (`w-dark-home.png` in the session scratchpad's `B-0410-qa/shots/`)
Related: B-0410

## What happens

On the advanced desktop home, the subscription panel shows «expires on 10.2…» for «expires on 10.2027»,
in every theme, though the line is short.

## What should happen

The line shows whole; a label is never cut.

## How to see it

Windows, advanced shell, a subscription with an expiry date: the subscriptions panel at the home's right.

## Evidence

The walk's capture.

## Notes

Probably older than B-0410; a fixed slot width likely.
