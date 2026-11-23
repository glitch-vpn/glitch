# B-0533: The TV's golden loop and focus checks are copied across test files

Domain: app-ui
Kind: debt
Weight: gets in the way
Found: 2026-11-23, a review of duplicated mechanisms, weighed against the next changes on the board
Related: B-0527

## What happens

`_frames` in `test/golden/tv_add_golden_test.dart:32`, `tv_home_golden_test.dart:27`, `tv_info_golden_test.dart:18`, `tv_settings_golden_test.dart:57`, and `_at` in five `test/features/home/tv/tv_home_*_test.dart` files; `docs/code-style.md` §5.2 and §5.6 put the golden matrix and shared helpers in `test/support/` (2a7eb483 already moved the Android override there).

## What should happen

The frame loop and the focus check in `test/support/tv_harness.dart`.

## Notes

The next changes that hit both copies: the options on a long OK (TV50–TV59) and B-0473's screens add more TV goldens. 10 test files, about −70 lines; TV Home's goldens gain the settle the others have — check none moves.
