# B-0036: Some goldens are still drawn at the old width breakpoints

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-09-04, the shell work, from its list of debts
Related: B-0009

## What happens

`test/support/pump_screen.dart` keeps `goldenSizes` — compact 390, medium 800, expanded 1200 — and its
`mediumSize` and `expandedSize` for the screens still drawn at the width breakpoints: settings, the
connection info, the cards. The breakpoints are gone from the product; the shells replaced them.

## What should happen

Each remaining screen moves to the shell matrix once B-0009 lands, and the width sizes go with the last
of them.

## Done

With B-0009 (`7bed27c`): the goldens are drawn per shell through `goldenShells`. `goldenSizes`, `mediumSize` and `expandedSize` are gone from `lib/` and `test/`, and the width-named images with them.
