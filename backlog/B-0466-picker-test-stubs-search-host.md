# B-0466: Test stubs of the app picker reload from the host when a search runs

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-11-16, the CI fix of `process_picker_test.dart` (B-0016)
Related: B-0016

## What happens

A test stub that extends `AppPickerController` and overrides only `build()` inherits `search()`. After its
250 ms debounce, `search()` reloads the rows from the real `InstalledAppsSource`, which answers
differently by host: on Windows it reaches the core, and on Linux, where no native core exists, it
answers `Unavailable`. `_StaticWindowsApps` (`test/support/process_picker_host.dart`) now overrides it.
These stubs do not yet:
- `_ManyApps` in `test/features/settings/rule_form_process_step_test.dart`;
- `_PickerWithArtwork` in `app_rule_icons_test.dart`;
- the stubs of `test/golden/app_picker_golden_test.dart` and `standard_routing_golden_test.dart`;
- the stub in `test/support/split_tunneling_host.dart`.

They pass on CI today. One that types into the search field would fail on Linux.

## What should happen

One shared stub with fixed rows, whose search filters those rows, serves every picker test.
