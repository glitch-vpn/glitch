# B-0239: Sizes in the app are written in Latin units in every language

Domain: copy, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the phone walk of B-0087; `lib/core/format/units.dart:5`
Related: B-0087

## What happens

In Russian the connection card reads «98.8 KB», the traffic limit «0 B / ∞», the geo files «21.7 MB»:
`formatBytes` takes its units from a hard-coded `['B','KB','MB','GB','TB']`, while the Android
notification already reads them from `notification.units.*` and shows «КБ», «МБ».

## What should happen

One source of the unit names, the slang keys, for the notification and every size the app draws.

## Done

6ca9b01..583056e (flow S provider and server choice, B-0117): see the commits named on the board. Goldens server_selection_* in every shell, read against SS3/SS4/SM3/SM4. Not walked live.
## Evidence

2026-11-26, B-0586's walk on the stick: durations too — Info and Home read «33s» and «2m 56s» in Russian, with Latin units.

