# B-0360: A long pasted config has no height cap with «Show all N lines»

Domain: app-ui, copy
Kind: debt
Weight: cosmetic
Found: 2026-11-06, the B-0333 build of the F2 rule
Related: B-0333, B-0339
Milestone: B-0401 (M9)

## What happens

F2's rule (B-0333, approved 2026-11-04) caps a tall config value in K7 and offers «Show all N lines»; the
app has no such string and draws the field at its full height.

## What should happen

The copywriter writes «Show all N lines» in six locales and the field caps as F2 draws it.

## Done

Superseded: the pages no longer draw a capped field with «Show all N lines»; F2's config editor grows to its
container and scrolls inside, as B-0339 built it.
