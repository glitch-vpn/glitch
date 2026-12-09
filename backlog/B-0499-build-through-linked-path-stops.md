# B-0499: A build started through a link to the checkout stops with a message

Domain: repo, platform
Kind: idea
Weight: gets in the way
Found: 2026-11-17, the person's debug install on a Pixel 9
Related: none

## What happens
A build started from a second path to the checkout (here a folder under the user's home that is a junction to the checkout's drive, a
junction to `F:\projects\Glitch-VPN\mobile`) after builds from the first reports success with an APK
that holds three `flutter_assets` entries: no fonts, no shaders, no `NativeAssetsManifest.json`. The app
then fails at its first database open, since `sqlite3` cannot find `libsqlite3mc.so` without the
manifest: «local store unavailable: ArgumentError» from `sqlite3_initialize`.

## What should happen
The build stops at once and names the path to build from, instead of producing an APK that installs and
fails.

## How to see it
On this machine: build from `F:`, then `flutter build apk --debug` from the junction's path (`CLAUDE.local.md` names it);
`unzip -l build/app/outputs/flutter-apk/app-debug.apk | grep -c flutter_assets` answers 3 (about 300
from `F:`). The build's `dart_build.d` names the `C:` path.

## Notes
The trap is described in the `windows-host` skill (*One path to the checkout*) and the `android-device`
skill, and still caught the person through an editor opened on the link. A check in
`android/app/build.gradle.kts` comparing the project directory with its real path
(`toPath().toRealPath()`, which resolves junctions and symlinks) would stop it on any machine; the
Windows build's CMake could do the same. Fixed for the person by `flutter clean` and a build from `F:`.

Probe, 2026-11-17: `gradlew help` started from the junction sees `settingsDir` as the `C:` path of
`mobile\android` and its `toPath().toRealPath()` as the `F:` one, so the check belongs in
`android/settings.gradle.kts`. A second build through the junction after a clean also packed three
assets: any build through the link breaks, not only one after builds from `F:`. The person, the same
day: not worth the check now.

## Card
Goal: A build started through a link to the checkout stops at once and names the folder to build from, and how to change to it.
Out of scope: deleting or changing the junction; rewriting the build onto the real path; a Windows stop, because CMake's real-path lookup does not resolve a Windows junction.
Domains: platform (`android/settings.gradle.kts` stops the Android build). The platform rule is in `docs/map/platform.md`; `windows-host` and `android-device` point at it.
Contract: none
Design: none
Copy: none
Flows: none. The message is a failed build, not a screen.
Done when: `gradlew help` from the real checkout succeeds; the same command from the junction fails and names the real checkout; `flutter analyze` is clean. Do not run the app.
Base: oss at 92b7d92416826755fe7ebb50482849812d5d1d26

## Done

The Android build stops when its project directory is a junction or a symlink, and the message names the resolved folder and says to change to it. `gradlew help` from the real checkout succeeds and from the junction fails with that message. `flutter analyze` is clean. A Windows build is unchanged, because CMake's real-path lookup does not resolve a junction. 6c8c86f69c0831550a8231618b47786c1e38ccc6.

## Cost

The coordinating session made the change itself. Domain and style reviewers could not be launched, so the session read the diff against the card and `docs/code-style.md`. QA was not run: the change is a failed build, and the app was not run.
