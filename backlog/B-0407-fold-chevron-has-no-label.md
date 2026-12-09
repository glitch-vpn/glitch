# B-0407: The config field's fold chevron has no label a screen reader can say

Domain: app-ui, copy
Kind: defect
Weight: cosmetic
Found: 2026-11-14, M9's B-0403 (folding)
Related: B-0403
Milestone: B-0401 (M9)

## What happens

The fold chevron in the config field's gutter is a tap target with no semantic label or tooltip; the gutter is
`ExcludeSemantics`, so a screen reader does not know a block can be folded or unfolded.

## What should happen

The chevron says «Fold» or «Unfold» (slang keys in six locales, the copywriter's) to a screen reader and as
a tooltip on the desktop.

## How to see it

`lib/core/ui/config_editor/`; a long JSON in the add-config field.

## Done

The rebased ab4915a6: the chevron is a button labelled «Fold»/«Unfold» with the same tooltip; only the line
numbers stay out of semantics.
