<!-- ABOUT: The release domain: the release workflow, the Windows installer, the store listing, the version,
and the licences and notices a shipped build carries. Its rules and traps, then its map. -->

# release

Cutting a release on a machine: the `release` skill.

## Rules and traps

### Channels

- Google Play is the primary channel (the AAB). GitHub Releases carries the APK, the Windows
  installer and their SHA-256 sums for sideloading, and the app's update check reads GitHub Releases.
  There is no S3 upload and no DNS manifest.
- A release is cut by pushing a tag, `v<version>`; CI builds the three artefacts and attaches them to a
  draft GitHub release, and the workflow sends nothing anywhere else. A tag with a `-` suffix is a
  pre-release. The AAB is a workflow artefact; nothing uploads it to Play. `pubspec.yaml`'s
  `version:` is the semantic version; the build number is CI's run number.
- A release job that needs a secret skips cleanly when the secret is absent, so a fork still builds.
  Where the secrets live: CLAUDE.md, *Hard rules*.

### What a shipped build is

- The Dart sources are MPL-2.0; the header a new file opens with: CLAUDE.md, *Before every commit*.
- A shipped binary links `libglitchcore`. Xray is MPL-2.0; the GPL comes from mihomo, `sing` and
  `sing-tun`, and whenever the core carries them the binary is a GPL-3.0 combined work. `NOTICE.md` says
  so and stays accurate: a change to the engines a build carries changes it in the same release.
- The licence of each component a build carries is shown in the app: `assets/licenses/` holds the texts of the
  core and its engines and of Wintun, each the upstream project's file at the version `libglitchcore`'s
  `go.mod` names, and `features/licences/data/component_licences.dart` registers them with the fonts' and
  the icon set's, and the Go modules the core links come as one more entry, the plugin's
  `THIRD_PARTY_GO_MODULES.txt` (`coreGoModuleNoticesAsset`). The database library's text (`sqlite3mc.txt`) names the release the `sqlite3` package's hook downloads (`lib/src/hook/assets.dart` and the package's tag): a bump of `sqlite3` re-reads it. A change to the engines or the core's pin changes that manifest and `NOTICE.md` in the
  same release (`docs/map/app-ui.md`, *Open-source licences*).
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
(`HKCU\Software\Classes\glitchvpn`). The service binary comes from the Windows build folder, which
`[Files]` takes whole.

The service's home, `%ProgramData%\GlitchVpnCore`, is created by the installer with its descriptor
already on it (`CreateDirectoryW` with an SDDL string, through Pascal Script's `external`), before the
service first starts: only SYSTEM and the Administrators reach it, named by well-known SID aliases,
since built-in accounts have localised names. Whatever is at that path on install, a folder, a link or
a file, is renamed aside and deleted, never adopted: its creator may hold a handle that rewrites the
ACL. The installer takes no directory choice, so the service binary lands in `Program Files`, and it
stops the app's processes by the path they run from. The uninstaller stops and deletes the service,
then deletes the home and `HKLM\SOFTWARE\glitch_vpn_core`, where the service publishes its pipe names.
An update over the proprietary layout removes `glitch_vpn.exe`, `libxrayawg.dll` and
`glitch_vpn_core_plugin.dll`.

A change to the `.iss` is checked by installing it, which needs the person or an elevated session.

### Commands

```sh
flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64,android-x64
flutter build appbundle --release --target-platform android-arm,android-arm64,android-x64
flutter build windows --release
```

The Android builds name the three ABIs the core ships for (armeabi-v7a, arm64-v8a, x86_64). A build
for any other ABI would install and fail to load the core. The GitHub release carries one APK per ABI,
since the core is about 70 MB in each; Play splits the AAB by itself.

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
- `installer/inno/glitch_vpn.iss`.
- `playstore/` — the store listing in each language, its icons, screenshots and notes.
- `ReleaseNotes.md`, `NOTICE.md`, `TRADEMARK.md`, `LICENSE`, `assets/LICENSE`, `assets/icons_src/NOTICE`,
  `assets/icons_src/LICENSE`, `assets/licenses/`, `README.md`.

### Talks to

- platform — the manifest's `applicationId` and the Windows runner's resources are what the stores
  and the installer ship.
- vpn — the plugin's `libglitchcore_version` decides which core a build carries, and so what
  `NOTICE.md` says.

### Tests

None run here: the workflow runs on GitHub, and the installer is checked by installing it.
