<!-- ABOUT: The release domain: the release workflow, the Windows installer, the store listing, the version,
and the licences and notices a shipped build carries. Its rules and traps, then its map. -->

# release

Cutting a release on a machine: the `release` skill.

## Rules and traps

### Channels

- Google Play is the primary channel (the AAB). GitHub Releases carries the APK and the Windows
  installer for sideloading, and the app's update check reads GitHub Releases. There is no S3 upload
  and no DNS manifest.
- A release is cut by pushing a tag, `v<version>`, and CI builds and publishes it. `pubspec.yaml`'s
  `version:` is the semantic version; the build number is CI's run number.
- A release job that needs a secret skips cleanly when the secret is absent, so a fork still builds.
  Where the secrets live: CLAUDE.md, *Hard rules*.

### What a shipped build is

- The Dart sources are MPL-2.0; the header a new file opens with: CLAUDE.md, *Before every commit*.
- A shipped binary links `libglitchcore`, and whenever that carries xray or mihomo (through `sing`) the
  binary is a GPL-3.0 combined work. `NOTICE.md` says so and stays accurate: a change to the engines
  a build carries changes it in the same release.
- `assets/` is not under the code licence. The mascot, the logo and the images are all rights reserved
  (`assets/LICENSE`); its exceptions are third-party works with their own terms — Tektur, Fira Sans and
  JetBrains Mono under the OFL, and the icon vectors, with the font built from them, as Material
  Symbols derivatives under Apache-2.0 (`assets/icons_src/LICENSE`). `assets/LICENSE` lists them, and
  `assets/icons_src/NOTICE` stays accurate when a glyph is added or its provenance changes.
- No registered trademark exists, so never write that one does — and never write the opposite, since
  rights in an unregistered mark arise from use and a public waiver gives them away. `TRADEMARK.md`
  says what is licensed, what is not and what forks are asked to do, and stays silent on legal status.

### The installer

`installer/inno/glitch_vpn.iss` installs for everyone, with an administrator: the app, and the
`GlitchVpnCore` service running as LocalSystem. It registers `glitchvpn://` for the user who installs
(`HKCU\Software\Classes\glitchvpn`), and its uninstall stops and deletes the service. A change to the
`.iss` is checked by installing it, which needs the person or an elevated session.

### Commands

```sh
flutter build apk --release
flutter build appbundle --release
flutter build windows --release
```

The Inno script compiles with `ISCC.exe` (`CLAUDE.local.md` says where it is); from Git Bash its
`/D…` and `/O…` options need `MSYS2_ARG_CONV_EXCL='*'` (`windows-host`).

### What CI runs

`ci.yml` runs two jobs. On Linux: `flutter pub get`, `build_runner` and `slang`, then
`git diff --exit-code` (a generated file left stale fails it), `flutter analyze`,
`dart run tool/areas.dart --check`, and `flutter test` over every `test/` directory except
`test/golden`. On Windows: `flutter test test/golden`, since the images are drawn there. A new
top-level directory under `test/` that holds tests goes into one of the two lists in the workflow.
Flutter is pinned to 3.44.6. No secrets, no upload; forks run it as it is.

## Map

Areas: `docs/map/areas/release.yaml`.

### Where it is

- `.github/workflows/ci.yml` — the checks on every push to `oss` and `main`, every pull request and by
  hand; it needs no secrets. See *What CI runs*.
- `.github/workflows/release.yml` — the release workflow; `.github/ISSUE_TEMPLATE/`.
- `installer/inno/glitch_vpn.iss`, `installer/wix/` (a template beside it).
- `playstore/` — the store listing in each language, its icons, screenshots and notes.
- `tools/release.dart`, `.env.release.example` — the uploader of the proprietary builds.
- `ReleaseNotes.md`, `NOTICE.md`, `TRADEMARK.md`, `LICENSE`, `assets/LICENSE`, `assets/icons_src/NOTICE`,
  `assets/icons_src/LICENSE`, `README.md`.

### Talks to

- platform — the manifest's `applicationId` and the Windows runner's resources are what the stores
  and the installer ship.
- vpn — the plugin's `libglitchcore_version` decides which core a build carries, and so what
  `NOTICE.md` says.

### Tests

None run here: the workflow runs on GitHub, and the installer is checked by installing it.
