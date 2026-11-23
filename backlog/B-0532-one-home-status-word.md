# B-0532: Home's status line words the tunnel's phase in two places

Domain: app-ui
Kind: debt
Weight: gets in the way
Found: 2026-11-23, a review of duplicated mechanisms, weighed against the next changes on the board
Related: B-0527

## What happens

`lib/features/home/presentation/home_screen.dart:163-178` and `lib/features/home/presentation/tv/tv_hero.dart:125-137` (copied in a3fe7050) each choose the status line's words for the tunnel's phase.

## What should happen

One function beside `visorLabel`, built on Info's `phaseWord`; the two blocks stay separate drawings, since TV13 lays them out differently.

## Notes

The next changes that hit both copies: B-0030 (M11) adds «Proxy · 127.0.0.1:10808» and «Proxy not running» to this line on every Home, the TV included. 3 files and a unit test.
