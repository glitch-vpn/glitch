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

## Card
Goal: A sheet's or a drawer's body can hold a lazy list that scrolls as the panel's one scroll, so a long list (the app picker, a server list) neither scrolls inside a scroll nor builds every row.
Out of scope: moving each existing panel onto it beyond the ones the card names in *What happens*; the app picker's redesign (B-0008).
Domains: app-ui (`lib/core/ui` panel containers).
Contract: the containers' API for a sliver or lazy body — named in the report, since B-0008 and B-0130 build on it.
Design: F12 (sheet/drawer) on the UI-kit; the pages win.
Copy: none.
Flows: from `dart run tool/areas.dart --files <changed>`.
Done when: a test pumps a panel with 1,000 rows and finds only the visible ones built, and one scroll position; existing panel goldens unchanged (or the moved ones listed); `flutter analyze` clean; areas' tests green.
Base: oss at 91f22ce6
