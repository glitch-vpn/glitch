# B-0539: Every TV golden file keeps its own copy of the same two helpers

Domain: app-ui, repo
Kind: debt
Weight: costs a little
Found: 2026-11-23, the style review of TV slice 12 (B-0469)
Related: B-0469

## What happens

`_expectGolden` and `_frames` are written out again in each TV golden file: `tv_home`, `tv_add`,
`tv_info`, `tv_settings` and, since slice 12, `tv_options` (`test/golden/tv_*_golden_test.dart`). A change
to how a TV golden is pumped or named has to be made five times.

## What should happen

The two live once, in `test/support/tv_harness.dart` beside the TV's other test helpers, and every TV
golden file calls them.

## Notes

Check that the five copies are still the same before merging them; one that differs says why or goes.
