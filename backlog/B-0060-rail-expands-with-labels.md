# B-0060: The rail still expands to 140 with labels, where the design's rail is 76 icons with tooltips

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-10-20, B-0009
Related: B-0009
Milestone: B-0069 (M3)
Size: S

## What happens

`side_rail.dart` keeps an expandable rail that opens to 140 with labels, and the shells' goldens draw its open state (`shell_open_rail_*`).

## What should happen

The rail is 76 wide, icons only, with a tooltip on each (`docs/map/app-ui.md`, *The shells*; K2). The open state, its toggle and its goldens go.

## Scope, 2026-10-20

The simple shell's rail has two items: it has no Info destination.

## Evidence

2026-10-21, B-0018: the rail's item is 66 high with an 18 icon, where the page draws 56 and 24.

2026-10-21, B-0107: the rail lays out at width plus half its chevron, 88.5 at scale 1, so a drawer's scrim starts at 88.5 and leaves a 12 px undimmed strip beside the rail (`container_drawer_simple_light.png`).
