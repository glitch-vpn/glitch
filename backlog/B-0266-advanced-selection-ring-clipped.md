# B-0266: The advanced servers table cuts the selection ring of a server, a group or Auto

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the person, on the advanced desktop; seen in `advanced_home_connected_dark.png`
Related: B-0033, B-0119
Milestone: B-0071 (M5)
Size: S

## What happens

A selected line in the advanced servers table (K12) draws its `accent-green` ring as a 1 px
`BoxShadow` spread outside its box (`servers_table.dart`, `_TableLine`). The next line paints its
own fill over it, so the ring's bottom side is missing (BrightWave in the golden), and at the column's
edges the scroll view's clip cuts its sides. The person sees it on servers, on a provider's group and on
Auto, at the edges or at the sides.

## What should happen

Every ring of the table — a selected server line, the selected or in-use group panel, the Auto line, in
every state (calm, hover, pressed) — is drawn whole, as K12 on the pages draws it, at the frame width
and wider (B-0033). The fix lives where the ring is drawn, not in each caller: the ring inside the box
or room left for it, without moving the columns.

## How to see it

`test/golden/goldens/advanced_home_connected_dark.png`: the selected BrightWave line's ring has no
bottom side. Live: the advanced shell, select a server, a group's Auto and the Auto line.

## Done

c9e7cc5..933fc8c: rings are drawn inside the box (`GlitchSurface.ring`, `surfaceRing`) on the table's
server and Auto lines, the Automatic chip, the in-use group panel and the select-server button, so no
neighbour or clip cuts them; a pixel test reads all four sides. The table keeps its columns at every
interface scale: the details column gives way down to the table's minimum (`ServersTable.minimumWidth`,
an 80 px name floor). The 36–44 px overflow the B-0265 Windows run saw was not reproduced at 1180.
