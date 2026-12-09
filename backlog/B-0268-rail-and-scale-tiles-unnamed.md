# B-0268: The side rail's items and the interface-scale tiles have no accessible name

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the B-0265 Marionette walk and its style review
Related: B-0265
Milestone: B-0072 (M6)

## What happens

A side rail item names itself only through a `Tooltip` and carries no `selected` state, and the four
interface-scale tiles in Settings are unlabelled gesture detectors: a screen reader reads them as
nothing, and a QA driver can reach them only by position. The bottom bar was given names in 82ea23f.

## What should happen

Each rail item is a `Semantics` button with its destination's name and `selected`, as the bottom bar's
items are; each scale tile is a button named by its value («0.75», «1», «1.25», «1.5») with `selected`.

## Done

The rail's items, the bottom bar's and the scale tiles share `SelectableButtonSemantics`; tests read
them through `expectSelectableButton`.
