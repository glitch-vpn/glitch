# B-0417: «Supported formats» stays dimmed after a fold is opened — not confirmed

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-14, M9's walk on the phone (seen twice, not looked into)
Related: B-0403
Milestone: B-0401 (M9)

## What happens

In the add sheet, after tapping a fold chevron to unfold, the «Supported formats» link stays dimmed; it was
normal before and while folded.

## What should happen

The link's look does not depend on folding.

## Notes

Reproduce first; the field's focus change on unfold is the suspect.

## Done

Not reproduced in a widget test (fold and unfold, focused and not: the row's colour and opacity unchanged);
the test stays as a guard (59da0482). The final phone walk looks again.
