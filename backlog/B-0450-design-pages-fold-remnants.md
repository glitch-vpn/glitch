# B-0450: The pages still document rows that fold in place where none does

Domain: design
Kind: debt
Weight: cosmetic
Found: 2026-11-14, the page text pass after the M9 digest sync
Related: B-0438, B-0434

## What happens

K13 (`design/cross-platform/kit-settings-page.jsx` ~135, ~164) still draws a `trail="collapsed"` row and
says «⌄ — раскрывается на месте», while F19's card no longer lists ⌄. `system.jsx` ~1225 and
`kit-settings-shared.jsx` ~40 document ⌄/⌃ in comments. The skill's `--segment` 28 row and «segmented
row — 32, 28 on…» may read as contradicting the 32 tab strip, though 28 is still right inside a row.

## What should happen

The pages document ⌄ only where a row still folds in place (the diagnostics check addresses), and the
segment heights say which is which: 32 at the toolbar's control height, 28 inside a row.

## How to see it

Read the lines above against F19's card and the Layout rules in the design-system skill.

## Evidence

The page text agent's report, 2026-11-14.

## Notes

Text only; no frame draws differently.

2026-11-15, the B-0453 agent: `design/cross-platform/kit-settings-page.jsx:23`, the `iconsOnly` comment, still says the settings tab strip drops its labels under a drawer on the simple desktop; settings stay whole under the drawer since B-0451.
