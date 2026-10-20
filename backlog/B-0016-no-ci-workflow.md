# B-0016: No CI workflow checks a change

Domain: release, repo
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the restructure inventory; `.github/workflows/` holds `release.yml` alone
Related: B-0014

## What happens

Nothing runs `flutter analyze`, the tests or the generators' check on a push or a pull request. The
areas tool's `--check` (`docs/map/areas/README.md`), which keeps every tracked file in an area, has no
job to run it either.

## What should happen

A CI workflow on push and pull request: `flutter pub get`, `dart run build_runner build
--delete-conflicting-outputs` and `dart run slang` with the tree left unchanged, `flutter analyze`,
`flutter test`, and `dart run tool/areas.dart --check`. The goldens need a decision: images are drawn
on Windows today, and Skia draws text differently per platform, so either the job runs on Windows or
the images are redrawn on the CI's system and drawn there from then on (the `goldens` skill).

## Notes

It needs no secrets, so it runs on forks as it is.
