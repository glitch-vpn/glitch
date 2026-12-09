# B-0434: The desktop's settings pages are laid out unlike each other and unlike the phone

Domain: app-ui, design
Kind: defect
Weight: gets in the way
Found: 2026-11-14, the person's walk of the desktop app (M9, B-0401)
Related: B-0401

## What happens

On the desktop, General, Connection and About are separate pages under a top navigation that runs into the app's header, and their rows, surfaces, positions and alignments follow no one rule. Rows have no right padding, so the controls at their end touch the background's edge. Hovering a row flickers through an extra colour, Material's leftover overlay. In the simple shell the column is centred, and adding a routing rule there makes everything jump to the left edge without motion.

## What should happen

The phone's settings read well because their rows sit in grouped surfaces (GlitchSettingsGroup). The desktop pages follow the same grouping, aligned to the left in both desktop shells, the controls inset from the surface's right edge, one hover colour with no Material overlay, and a navigation between them that stands clear of the header.

## How to see it

Windows, both desktop shells: Settings, then General, Connection, About; hover a row in General; in the simple shell add a routing rule.

## Evidence

The person's report, 2026-11-14.

## Notes
The person, 2026-11-14: keep the top tabs for General, Connection and About, redone — K14's look, standing clear of the app's header with the pages' own gap; each page's content in grouped surfaces as on the phone, aligned to the left in both desktop shells.

## Done

110d9630..56f14be9: the desktop settings pages are grouped surfaces in one left 640 column in both shells, controls 12 inside the surface, one hover colour; the tabs are K14's segmented control (`GlitchSegmented.tabs`) 12 below the header, the Info tabs too; Standard Routing's DNS choices are one group. Walked on the M9 walk at 56f14be9 (phone and Windows, 2026-11-14).
