---
name: release
description: Prepare a Glitch VPN release — version bump, release notes, verification, and local artifact build
disable-model-invocation: true
---

# Release

Releases are cut by **tag push** (`v0.5.0`); CI builds and publishes. This skill prepares the
commit and, optionally, builds artifacts locally to check them before tagging.

## Arguments

- `version` (required), e.g. `0.5.0`
- `platform` (optional): `android`, `windows`, `all` (default: `all`)

## Channels

- **Google Play** — primary channel, AAB from CI.
- **GitHub Releases** — sideload channel: APK and the Windows installer. In-app update
  checks read from here.

There is no S3 upload and no DNS manifest. If you find code or workflow steps referencing
them, report it — that is leftover from the proprietary build.

## Steps

1. **Bump `version:` in `pubspec.yaml`.** The build number comes from CI (`github.run_number`),
   so the committed value is the semantic version.

2. **Update `ReleaseNotes.md`**: new section at the top with version and date. Summarise
   commits since the last tag, grouped user-visible first. Ask the user rather than inventing
   a highlight.

3. **Verify — all three must pass before anything is built:**
   ```bash
   flutter analyze
   flutter test
   dart run build_runner build --delete-conflicting-outputs   # confirm no generated drift
   ```
   If any fail, stop and report. Do not build on red.

4. **Build locally** (optional check before tagging):
   ```bash
   flutter build apk --release        # android
   flutter build windows --release    # windows
   ```

5. **Report** artifact paths, sizes, and any analysis or test warnings.

## Rules

- Never commit, tag or push automatically — the user reviews first.
- Never bypass hooks or signing.
- Release jobs requiring secrets must skip cleanly when the secrets are absent, so forks can
  still build. If you touch the workflow, preserve that.
- `NOTICE.md` must stay accurate: shipped binaries link `libglitchcore` and are GPL-3.0
  combined works whenever xray or mihomo is included. If the engine composition changed,
  update it in the same release.
