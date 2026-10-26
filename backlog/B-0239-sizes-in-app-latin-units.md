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
