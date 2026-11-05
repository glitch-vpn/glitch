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

## Done

eb6c6f8 (with the shared components' integration, b932f9f): the rail is 76 of icons with a tooltip beside each, items 56 with a 24 icon and a 1px right edge (K2); the simple shell has home and settings; the open state, its toggle and their goldens are gone. K2 still draws a 140 `sidebar-opened` variant on the pages: the card wins, and the pages go back to the design.

## Done

Closed by B-0340 (oss b5bcf89c, rebased): the rail is 56 wide (`metrics.rail`) with 40 square items
(`metrics.railItem`), radius 8, icons only with a tooltip, no open state; K2 no longer draws an expanding
variant. The numbers above (76, 56-high items, a 140 variant) are the previous design's.

