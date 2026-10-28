# B-0299: Tab cannot reach the settings below the list's build edge

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-10-27, B-0288's keyboard walk on Windows
Related: B-0288
Milestone: B-0072 (M6)

## What happens

Settings is a lazy `ListView(children:)` (`settings_screen.dart:81`), so the controls past the cache
edge are not built: Tab cannot reach the routing rules, their delete buttons, Add rule, the geo address
fields and the DNS card body, and near the end of the page about five Tab presses land on stops that draw
no ring and do not scroll the list.

## What should happen

Every control of Settings is reachable by Tab in order, and the list scrolls to the focused one; no Tab
lands on an invisible stop.

## Done

32f334ec..6bf15ae0 (rebased): Settings is built whole, and `GlitchRevealKeyboardFocus` scrolls a control
Tab brings in into view — the invisible stops were controls above the viewport that took focus with no
scroll. Walked on Windows: 49 Tabs from Language to the last DNS field, each ringed and on screen.
