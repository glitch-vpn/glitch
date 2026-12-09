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

## Card
Goal: Picker tests keep the rows they were given when a search runs, on every machine.
Out of scope: the production picker's search, which still reloads from the installed-apps source. No device is driven.
Domains: app-ui, the test stubs of the app picker.
Contract: none. Search on the stub uses the list's existing match (`matchingApps`).
Design: none.
Copy: none.
Flows: none. Nothing on a screen moves.
Done when: the picker tests pass three runs in a row, `flutter analyze` is clean, `dart run tool/areas.dart --check` passes.
Base: oss at f7c0e5a4

## Done, 2026-11-20

`FixedAppPicker` (a47edd80) is the one stub. Its search narrows the rows the test handed it, and a loading or unavailable listing stays as it is. It does not read the installed-apps source. The production controller is unchanged: its search still reloads from that source, and that is the right seam. The stubs were what reached the host.

The picker tests — the stub, the controller, the process and split-tunnel pickers, the rule form and drawer, and the picker goldens — passed three runs in a row, 98 tests each. `flutter analyze` was clean. `dart run tool/areas.dart --check` passed.

## Cost

The coordinator made the change itself. No separate builder, and no device walk: the card names no flow, and the task said not to drive a device.

Reviewed after the commits, both on Grok 4.7 Extra High: the style review and the app-ui review. Neither had a finding. The pre-commit passes for comments and names were part of the style review.
