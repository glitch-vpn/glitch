# B-0280: A sheet's or drawer's body cannot hold a lazy list, so a long one scrolls inside a scroll

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-10-27, B-0114 (the routing import's rule list)
Related: B-0114, B-0249
Milestone: B-0072 (M6)

## What happens

The F6 sheet's and F12 drawer's body is a plain `SingleChildScrollView`, so a list that must build lazily
— the routing import's rules, thousands from a 64 KiB link — is bounded at 12 rows and scrolls on its own
inside the body, where the pages draw one scroll.

## What should happen

The containers take a sliver body, so a lazy list scrolls with the rest of the body as one scroll.
