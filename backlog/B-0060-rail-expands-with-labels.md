# B-0060: The rail still expands to 140 with labels, where the design's rail is 76 icons with tooltips

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-10-20, B-0009
Related: B-0009

## What happens

`side_rail.dart` keeps an expandable rail that opens to 140 with labels, and the shells' goldens draw its open state (`shell_open_rail_*`).

## What should happen

The rail is 76 wide, icons only, with a tooltip on each (`docs/map/app-ui.md`, *The shells*; K2). The open state, its toggle and its goldens go.
