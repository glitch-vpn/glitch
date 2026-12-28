---
name: release
description: Prepare a Glitch release — the version, the release notes, the checks, a local build of each artefact — and tag it when the person asks. Load it when a release is being cut or its artefacts checked.
---

# Release

This skill prepares the commit a release tag (`v0.5.0`) is cut from and, optionally, builds the
artefacts here to check them before the tag. How a release is cut and published, what it ships and the
rules it keeps — channels, secrets, licences, the installer — are `docs/map/release.md`.

## Arguments

- `version` (required), such as `0.5.0`.
- `platform` (optional): `android`, `windows` or `all` (the default).

## Steps

1. **Bump `version:` in `pubspec.yaml`.** The build number comes from CI's run number, so the committed
   value is the semantic version.
2. **Write `releases/<version>.json`** from `releases/README.md`: the security flag, `play: false`, and
   the notes in six locales (the `copywriter` agent writes them; ask the person for the highlights). A
   security fix's notes say only «fixes a security issue». The tag fails without this file, a test
   tag too.
   Renew the app's geo files: `python -I tool/renew_geo.py`, then `flutter test test/data/geo/built_in_geo_file_test.dart`,
   and commit them on their own (`docs/map/release.md`, *Renewing the geo files*).
3. **Check — all must pass before anything is built:**
   ```sh
   dart run build_runner build --delete-conflicting-outputs   # no generated drift
   dart run slang
   flutter analyze
   flutter test
   ```
   If any fails, stop and report. Do not build on red.
4. **Build here** (optional, before the tag):
   ```sh
   flutter build apk --release --flavor github
   flutter build appbundle --release --flavor play
   dart run tool/release_files.dart --tag v<version> --notes releases/<version>.json --sums <SHA256SUMS> --out <dir>
   flutter build windows --release
   ```
   The installer compiles from the release build with `ISCC.exe` (`docs/map/release.md`, *Commands*);
   `installed.yml` installs it on GitHub's Windows, over a change to `installer/inno/` and over the release's own. Before a
   candidate, `dart run tool/devices/run.dart` and `tool/devices/windows/windows_sleep.ps1` have passed, and the person has
   `docs/qa/by-the-person.md`. The integration and engine checks in section 9 of the `task` skill must also
   pass in CI before a candidate goes out, and nobody presses through the app by hand to verify the release.
5. **Once the app is on Google Play and a version's rollout reaches everyone**, commit `play: true` in
   the version's file and run the release workflow by hand with the version (`docs/map/release.md`, *Release notes*).
6. **Commit** the version and the notes, as AGENTS.md says. **Tag and push only when the person asks**, and
   tag the commit the merge queue put on `main`: the release refuses any other. A candidate is the same commit
   and notes tagged `v<version>-rc.<n>`, with `pubspec.yaml` at `<version>`. A final or candidate tag also needs
   the signing secrets set (`docs/map/release.md`, *Channels*).
7. **Report** the artefacts' paths and sizes, and any analysis or test warning.

## Rules

- Never bypass a hook or signing.
- A change to the workflow keeps a final or candidate tag failing without the release key, and a fork building
  without secrets, as `docs/map/release.md`, *Channels*, says.
- `NOTICE.md` is checked against the engines the build carries (`docs/map/release.md`, *What a
  shipped build is*).
- A step that still uploads to S3, reads a DNS manifest or initialises submodules is left over from the
  proprietary build: report it and file it (the `backlog` skill), rather than running it.
