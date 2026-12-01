# B-0607: Reduce motion cannot be turned off on the stick: the write fails

Domain: data, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-01, the qa walk of B-0592 on the stick
Related: B-0579, B-0592

## What happens

On the stick (`io.github.glitchvpn.debug`, oss c9c21eb4), Settings › Interface › Reduce motion stays on
when OK is pressed on it. Each press logs `local store unavailable: SqliteException(1)` thrown while
sqlite prepares the update (`SettingsRepository._write`, settings_repository.dart:466, from
`_InterfaceSection.build`, tv_settings_main.dart:229). A theme choice writes the same row without an
error. The switch shows nothing of the failure.

## What should happen

The choice is stored and the switch turns off; a write that fails says so.

## How to see it

The stick, Settings › Interface › Reduce motion, OK.

## Notes

Not proven: the database may stand at schema 39 without the `reduce_motion` column, left by a build that
was never committed. Only one commit set schema 39 (8ff09809), and its step adds that column. The log
carries the code alone, not sqlite's message, so "no such column" cannot be read from it.
