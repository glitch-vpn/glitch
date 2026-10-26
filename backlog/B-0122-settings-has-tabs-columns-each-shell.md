# B-0122: Settings has its tabs and columns on each shell, and a settings home on the phone

Domain: app-ui
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0072 (M6)
Depends on: B-0108
Size: M

## What happens

Settings is one scrolling list: Interface, then Connection.

## What should happen

K13's tabs General, Connection, Routing, DNS and About, with the page columns of each shell; F19 blocks
on the phone's settings home (NS1, NP1, NM1, NM2).

## Evidence

2026-10-21, the golden pass after B-0018/B-0019: the Routing and DNS rows' chevrons point left; the pages say no chevron points left.

2026-10-21, B-0108: K14's engine row of four segments at an 88 minimum does not fit a 358 column on the phone; the segmented control shrinks and ellipsises («AMNEZIA-…»). The settings screen decides between `fill` and a smaller item width.

2026-10-26, q37: the desktop's settings tabs (NS, NP) are redrawn as F19 titled sections, the rule the
phone already follows; today the pages draw them as rows without a surface.

2026-10-26, B-0261: the desktop settings card is capped at 520, so the balancer strategy selects are 230
wide instead of NP1's 360 to keep their titles on one line; the tabs' columns of NP1 give them back.
