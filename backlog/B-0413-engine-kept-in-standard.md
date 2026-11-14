# B-0413: Leaving Advanced resets the engine to Auto

Domain: app-ui, design
Kind: defect
Weight: gets in the way
Found: 2026-11-14, the design digest sync after B-0411 (the pages contradict themselves)
Related: B-0411
Milestone: B-0401 (M9)

## What happens

Switching the interface mode from Advanced to Standard writes `EngineMode.auto`
(`lib/features/settings/presentation/settings_controls.dart` ≈:48). K14 on the pages says the same; K15 and
flow N (steps 14, 51) say what Advanced set stays in force in Standard.

## What should happen

The person's rule (`docs/map/app-ui.md`: an Advanced-only setting keeps its value when the mode goes back to
Standard and stays in force there, only not drawn): a pinned engine stays pinned in Standard. Leaving Advanced
writes nothing but the mode. K14's rule on the pages says so.

## Done

The pages and d5488fe4: leaving Advanced writes only the mode; a pinned engine stays pinned in Standard.
Connect, pings, update routes and rule support already read the stored mode.
