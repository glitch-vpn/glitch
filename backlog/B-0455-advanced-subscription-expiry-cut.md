# B-0455: The advanced subscription panel cuts a short expiry line

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-15, the B-0410 walk at cc91de1e (`w-dark-home.png` in the session scratchpad's `B-0410-qa/shots/`)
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

## Done

893161ca..d231b7ae: the advanced footer's status column is as wide as its widest word (96 at least) and the provider name gives way; the phone's line keeps the word and lets the bar give way; the simple bar lets the name give way; a fit test covers the longest words in six locales at the three shells. Walked at d231b7ae on Windows: «expires on 10.2027» whole in English, Russian and German in the advanced panel and the simple bar. Other status words, a long name and the phone line need a subscription that sends them; the person's data has one with an expiry only.
