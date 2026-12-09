# B-0607: Reduce motion cannot be turned off on the stick: the write fails

Domain: data, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-01, the qa walk of B-0592 on the stick
Related: B-0579, B-0592

## What happens

On the stick (`io.github.glitchvpn.debug`, oss 5210aa3a), Settings › Interface › Reduce motion stays on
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
was never committed. Only one commit set schema 39 (9444ad12), and its step adds that column. The log
carries the code alone, not sqlite's message, so "no such column" cannot be read from it.

## Done

No code defect. The stick's database stood at schema 39 with a `simple_mode` column and no
`reduce_motion`: a build that was never committed, from before the setting was renamed, had stamped 39 on
its own shape, so `upgrade-to-39` never ran there, and sqlite answered `no such column: reduce_motion`
(read through a throwaway probe). The migration and its test are right. The database was repaired in
place through the same probe, the configs kept, and the switch now turns off and on; its stored value is
on. The switch did report the failure, through the error toast every settings write uses, cut on one line
(B-0608). The trap is in `docs/map/data.md`, *The encrypted database*, and the android-device skill.

## Cost

One investigation run with a probe build, and one repair.
