# B-0693: The F19 generator and its card disagree on the toast's action

Domain: design
Kind: debt
Weight: cosmetic
Found: 2026-12-08, the designer of B-0686, `tool/design/cards/f19.py:167`
Related: B-0686

## What happens
The F19 «found» caption reads «Settings в тосте» in its generator, `tool/design/cards/f19.py:167`, and «Change в тосте»
in the card it writes, `design/ui-kit/settings-group.jsx:190`. Running `apply.py` rewrites the card's line back. K50
(`K50-own-traffic.jsx:143`) and flow R (`flow-R.js:17`) say «Settings».

## What should happen
One wording in both, the one the toast in K50 actually shows, and the generator the source of it.

## Done
The generator and the card both say «Settings», as K50 and flow R do (`f3c9a9c9f`, B-0686's UI-kit translation).
