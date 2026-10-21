# B-0232: A delivered profile's geo files are fetched only when the user refreshes them in Settings

Domain: data
Kind: defect
Weight: blocks a release
Found: 2026-10-21, the conformance suites of routing.md and geo.md
Related: B-0081, B-0082
Milestone: B-0067 (M1)
Size: S

## What happens

The only caller of `refreshSource` is `geo_settings_controller`; `buildAssets` needs an already-fetched
source. A delivered profile's file is not fetched, its tags stay unchecked, and nothing re-checks a file
on an interval. geo.md says import checks the tags and the client re-checks on its own interval.

## What should happen

A profile's arrival fetches the files it names (in the background, with the 40 MB ceiling), the check
runs on that file, and the files are re-checked on an interval with their validators.
