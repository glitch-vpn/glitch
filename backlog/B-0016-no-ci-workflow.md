# B-0016: No CI workflow checks a change

Domain: release, repo
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the restructure inventory; `.github/workflows/` holds `release.yml` alone
Related: B-0014
Milestone: B-0076 (M10)
Size: M

## What happens

Nothing runs `flutter analyze`, the tests or the generators' check on a push or a pull request. The
areas tool's `--check` (`docs/map/areas/README.md`), which keeps every tracked file in an area, has no
job to run it either.

## What should happen

A CI workflow on push and pull request: `flutter pub get`, `dart run build_runner build
--delete-conflicting-outputs` and `dart run slang` with the tree left unchanged, `flutter analyze`,
`flutter test`, and `dart run tool/areas.dart --check`. The goldens run on a Windows runner, where the
images are drawn today, since Skia draws text differently per platform.

## Notes

It needs no secrets, so it runs on forks as it is.

Decided by the person on 2026-10-20 (D-4): goldens run in CI on a Windows runner.

## Card
Goal: Every push to `oss` or `main`, and every pull request, runs the checks a commit needs. The generators
must leave the tree unchanged, the analyzer must be clean, the tests must pass with the goldens, and the
areas check must pass. It needs no secrets, so a fork runs it as it is.
Out of scope: the release workflow (B-0014), signing (B-0155), any upload.
Domains: repo, `.github/workflows/ci.yml`; release, `docs/map/release.md` says what CI runs.
Contract: none.
Design: none.
Copy: none.
Flows: none. Its proof is a green run on GitHub.
Done when:
- the workflow pins Flutter 3.44.6 stable, caches pub, runs on `push` (oss, main), `pull_request` and
  `workflow_dispatch`, and fails on a diff left by `build_runner` or `slang`;
- goldens run on a Windows runner (the person's decision D-4); the rest may run on Linux;
- the coordinator pushes `oss` and the run is green. A red run comes back to the builder with its log.
Base: oss at 328b5dd0
