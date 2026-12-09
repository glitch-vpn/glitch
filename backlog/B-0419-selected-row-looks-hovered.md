# B-0419: A selected server row looks the same as a hovered one

Domain: app-ui, design
Kind: defect
Weight: gets in the way
Found: 2026-11-14, M9's walk on Windows
Milestone: B-0401 (M9)

## What happens

The advanced home's table draws a selected row (`_TableLine` → `GlitchSurface(selected:)`) with the same fill as
a hovered one, so with the pointer over the table the user cannot tell which server is selected.

## What should happen

Selected and hovered read apart, as K12 draws them (read the frame; if the pages draw them alike, the design
decides a selected look that survives hover).

## Done

Built as K12 draws it since 0cfb61ef: hover `surface`, pressed `surface2`, selected `surface3` unchanged under
the pointer (a test holds it, 4e69830f). In the dark theme `surface` (#1C1C1C) and `surface3` (#2D2D2D) sit close
on black — a stronger selected look is the design's decision, asked of the person.
