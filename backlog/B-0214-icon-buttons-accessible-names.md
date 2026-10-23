# B-0214: An icon-only button has no accessible name

Domain: app-ui, copy
Kind: debt
Weight: gets in the way
Found: 2026-10-21, B-0105's builder
Related: B-0105
Milestone: B-0069 (M3)
Size: S

## What happens

F1's icon-only buttons carry `Semantics(button: true)` and no label, so a screen reader says «button».

## What should happen

Every icon-only button names its action, from a string in the six locales (the copywriter writes them).

## Done

189c253, a334f1d: `GlitchButton.icon` and `GlitchButton.secondaryIcon` take a required `semanticLabel` from `accessibility.*`, and `icon_button_semantics_test.dart` checks every icon-only button on the top bar, the container header and the empty list.
