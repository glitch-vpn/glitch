<!-- ABOUT: The release domain: the release workflow, the Windows installer, the version,
and the licences and notices a shipped build carries. Its rules and traps, then its map. -->

# release

Cutting a release on a machine: the `release` skill.

## Rules and traps

### Channels

- GitHub Releases is the channel of v1, and Google Play follows after it (the person, 2026-11-16): a release
  builds the AAB, `Glitch-<version>.aab`, and uploads it nowhere. GitHub Releases carries the APKs, the Windows
  installer and portable ZIP, the corresponding source archive, their SHA-256 sums and
  `release.json`, and the app's daily update check
  reads that asset (`releases/latest/download/release.json`, or by the tag `releases.atom` names for test
  versions, no GitHub API). The published names are `Glitch-<version>-<abi>.apk`,
  `Glitch-<version>-universal.apk`, `Glitch-<version>.exe`,
  `Glitch-<version>-portable.zip` and `Glitch-<version>-sources.tar.gz`. `release.json`
  records the file name of each ABI's APK, and the app downloads that name, so an install of the universal APK is
  updated to its ABI's own. There is no S3 upload and
  no DNS manifest.
- A release is cut by pushing a tag, `v<version>`; CI builds the artefacts and attaches them to a
  draft GitHub release whose body comes from the version's notes (*Release notes*), and the workflow
  sends nothing anywhere else. The AAB and Play's «What's new»
  are workflow artefacts; nothing uploads them to Play. `pubspec.yaml`'s
  `version:` is the semantic version; the build number is CI's run number.
- A tag is `v<version>`, a release candidate `v<version>-rc.<n>` or a test tag `v<version>-ci.<n>`; the first
  job refuses any other. The two with a suffix make a pre-release. The version the app shows and compares is the
  tag's, suffix included: Android's `versionName`, the Windows executable, the installer and every asset name. The
  numeric file versions of the executable and the installer leave the suffix out.
- The run number orders the builds: a final tagged after its candidate has the higher `versionCode`, which
  Android needs to install it over the candidate. A re-run keeps its number, so a final that failed before a
  later candidate was tagged is tagged anew, not re-run.
- Every APK of a release carries one `versionCode`, 10000 plus the run number: Android would refuse the universal APK
  over an ABI's own, or an update from the one to the other, if the codes differed. `android/app/build.gradle.kts`
  sets it over Flutter's own numbering of split APKs, and the release fails when an APK has another. The AAB carries the
  run number alone.
- A candidate's page is a GitHub pre-release, and `releases/latest` leaves those out: the update check offers it
  only where Test versions is on, by default in a candidate (`docs/map/data.md`, *Schema 56*). A test tag's
  build is offered to nobody: its throwaway key makes Android refuse it over another install. With the switch off, until a first
  final is published the address answers 404 with no redirect, and a candidate says it is up to date; a final
  takes that answer for a failed check.
- A tag is built only from a commit the merge queue passed: `release.yml`'s first job asks for a successful
  `merge_group` run of `ci.yml` on it, a pre-release tag's commit included, and nothing builds without
  one. A fork has no queue, so there the step is skipped.
- A final or candidate tag in `glitch-vpn/glitch` is signed with the release key or not built, so that a
  candidate's installs update to the final and keep their servers (the person, 2026-12-22): the first job fails when
  one of the four signing secrets (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`) is not set,
  and after the build each APK's certificate is held to `RELEASE_CERTIFICATE` in `release.yml`, the one place its
  SHA-256 stands. An APK under another key could never be updated: Android refuses the next one.
- A test tag never reads the secrets, and a fork need not have them: their APKs are signed with a key
  made for the run, and the run says so in a warning. No other build installs over such an APK.
  Where the secrets live: AGENTS.md, *Hard rules*.

### Release notes

`releases/<version>.json` is the one source: the version, a `security` flag, `play` (whether Google Play
offers the version to everyone) and notes in the six locales, at most 400 characters each. One file per
version, not one file with a section per version: a release's notes diff and review on their own, and the
workflow takes the file the tag names. `releases/README.md` holds the template.

`tool/release_files.dart` validates the file against the tag and writes, from it and `SHA256SUMS.txt` (with
each APK's byte size read from the built file, or preserved from the previous `release.json` on `play-available`):
the GitHub release's body (English, then the other languages), `release.json` (`version`, `security`,
`play`, `notes` per locale, `apks` by ABI with each file's name, SHA-256 and `size` in bytes) and Play's
«What's new» in fastlane's layout (`fastlane/metadata/android/<play locale>/changelogs/default.txt`,
uploaded as the `play-whats-new` artefact). A tag without its file, or a file with a missing locale or a
note over the limit, fails the release.

The draft release body also links the app, plugin and core tags and names their full commits, using
the revisions exported by the source archive script. A pre-release uses the base version's notes
file, and a candidate's body says above them, in each language, that it is one and where to report problems
(`_candidateNotes` in the tool), so the final needs no other
notes. A pre-release's manifest and asset names keep its suffix. A test tag is no exception, on a
fork too: `v1.0.0-ci.1` needs `releases/1.0.0.json` in the commit it tags, and without it the run builds
everything and fails in its last job.

The Windows portable ZIP contains the Release build with an empty `portable` marker beside
`glitch.exe`. The workflow appends an English note about the ZIP's data and key to the GitHub
release body under Assets.

`play` is `false` at the tag. Once the app is on Google Play and a version's rollout reaches everyone,
commit `play: true` and run the release workflow by hand with the version (`play-available`): it rewrites
that release's `release.json`, so a Play install is not told of a version Play lacks.

A security fix's notes stay generic, in every output: `security: true` and «fixes a security issue», no
vulnerability, place or trigger, until most users have updated (`releases/README.md`).

### Android flavours

`play` and `github`, one dimension (`distribution`) in `android/app/build.gradle.kts`. The `github` flavour
alone declares `REQUEST_INSTALL_PACKAGES`, in `android/app/src/github/AndroidManifest.xml`, since it
installs an update itself; Google Play's policy forbids it in the `play` build, which never installs.
CI builds the APKs with `--flavor github` and the AAB with `--flavor play`, and a step fails the run if
the `play` merged manifest holds the permission. The Dart side reads the flavour as `appFlavor`
(`package:flutter/services.dart`), which `--flavor` sets; it is `null` on Windows. `pubspec.yaml`'s
`default-flavor: github` keeps a plain `flutter run` and `flutter build apk` on the `github` flavour.
Output names carry it: `app-github-debug.apk`, `app-<abi>-github-release.apk`,
`bundle/playRelease/app-play-release.aab`.

### What a shipped build is

- The Dart sources are MPL-2.0; the header a new file opens with: AGENTS.md, *Before every commit*.
- A shipped binary links `libglitchcore`. Xray is MPL-2.0; the GPL comes from mihomo, `sing` and
  `sing-tun`, and whenever the core carries them the binary is a GPL-3.0 combined work. `NOTICE.md` says
  so and stays accurate: a change to the engines a build carries changes it in the same release.
- The licence of each component a build carries is shown in the app: `assets/licenses/` holds the texts of the
  core and its engines and of Wintun, each the upstream project's file at the version `libglitchcore`'s
  `go.mod` names, and `features/licences/data/component_licences.dart` registers them with the fonts' and
  the icon set's and the flags', and the Go modules the core links come as one more entry, the plugin's
  `THIRD_PARTY_GO_MODULES.txt` (`coreGoModuleNoticesAsset`). The database library's text (`sqlite3mc.txt`) names the release the `sqlite3` package's hook downloads (`lib/src/hook/assets.dart` and the package's tag): a bump of `sqlite3` re-reads it. A change to the engines or the core's pin changes that manifest and `NOTICE.md` in the
  same release (`docs/map/app-ui.md`, *Open-source licences*).
- `assets/` is not under the code licence. The mascot, the logo and the images are all rights reserved
  (`assets/LICENSE`); its exceptions are third-party works with their own terms — Tektur, Fira Sans and
  JetBrains Mono under the OFL, and the icon vectors, with the font built from them, as Material
  Symbols derivatives under Apache-2.0 (`assets/icons_src/LICENSE`); the flags are country-flag-icons under MIT,
  drawn from a pinned release by `tool/make_flags.py`, never edited by hand; `assets/geo/` is v2fly's geoip, CC-BY-SA-4.0
  with DB-IP's data under CC-BY-4.0, and domain-list-community, MIT. `assets/LICENSE` lists them, and
  `assets/icons_src/NOTICE` stays accurate when a glyph is added or its provenance changes.
- No registered trademark exists, so never write that one does — and never write the opposite, since
  rights in an unregistered mark arise from use and a public waiver gives them away. `TRADEMARK.md`
  says what is licensed, what is not and what forks are asked to do, and stays silent on legal status.

### Renewing the geo files

- The geo files the app carries (`docs/map/vpn.md`, *The geo databases are ours, not the core's*) are the floor under the
  ones it fetches, so a release takes the latest: `python -I tool/renew_geo.py` takes those of v2fly/geoip and
  v2fly/domain-list-community, checks each against the digest published beside it, and writes the packed files, their
  licence texts, the digest, size and release in `geo_defaults.dart` and the categories in `built_in_geo_codes.dart`. `--pinned` writes the releases already named
  again, to the same bytes.
- The script stops when a project's `LICENSE` has another title or its README no longer has the sentence on DB-IP's data.
  It cannot tell what the data was built from: before a geoip is committed, a person reads the `config.json` and the
  build workflow at its tag. Another database than DB-IP's can carry terms that forbid shipping it.
- They are committed, so a build, a test and the source archive need no network for them. A renewal adds about 5 MB to
  the repository's history.
- Their ending is `.packed`: Android's packaging unpacks a `.gz` asset and drops the ending.

### Corresponding source

The draft release attaches `Glitch-<version>-sources.tar.gz` and records its checksum in
`SHA256SUMS.txt` so the corresponding source for the GPL-3.0 combined work is available alongside
the binaries. The archive contains the app at its release tag, the plugin at the app's pin, and
the core at the tag in the plugin's `pubspec.yaml`. Its root README records the tags, commits and
build instructions. The core's `vendor/` holds its Go dependencies for builds without a module
proxy. Only files exported from Git and the generated vendor tree and README go into the archive.

From the app checkout, use Python 3.12 or newer, Git and Go to rehearse the archive.

```sh
python3 -I tool/release_sources.py v<version> dist
```

Use `HEAD` in place of the tag for a rehearsal from a committed revision. The command prints the
resolved revisions as JSON on stdout for `tool/release_files.dart --sources`.

### The installer

`installer/inno/glitch_vpn.iss` installs for everyone, with an administrator: the app, and the
`GlitchVpnCore` service running as LocalSystem. It registers `glitch://` under `HKA\Software\Classes\glitch`: with the
installer's administrator install that is `HKLM`, for every account, and a per-user install, which this one
does not offer, would write `HKCU`. The service binary comes from the Windows build folder, which
`[Files]` takes whole. On create and on update it sets the service's access list to Windows' default plus the right
to start it (`RP`) for interactive users (`IU`), before the start, so Connect starts a stopped service with no
administrator prompt. Stopping and changing it stay with administrators.

Setup and the uninstaller find Windows' own tools and modules: a program is started by its full path, and
`UseWindowsOwnToolsAndModules`, the first thing each of the two does, sets `SystemRoot`, `windir`, `PATH` and `PSModulePath`
to Windows' folders and removes the variables that choose the .NET runtime, for every program started after it. A new step
needs nothing of its own for that. `PSModulePath` names its folder twice: PowerShell extends
a value equal to the machine's, which may be that folder alone.

The build brings the Visual C++ runtime: `windows/CMakeLists.txt` installs `vcruntime140.dll`,
`vcruntime140_1.dll` and `msvcp140.dll` from the newest `VC/Redist/MSVC/<version>/x64/Microsoft.VC*.CRT` of the
Visual Studio that builds the app (`VCToolsRedistDir`, else found beside the compiler) into the Release folder, so
`[Files]` packs them and a copy run without installing has them, and the build fails when they are missing. A clean
Windows has no runtime, and the app exits with `0xC0000135` without it. Their licence note is a catalogue row
(`assets/licenses/vc-runtime.txt`).

The service's home, `%ProgramData%\GlitchVpnCore`, is created by the installer with its descriptor
already on it (`CreateDirectoryW` with an SDDL string, through Pascal Script's `external`), before the
service first starts: only SYSTEM and the Administrators reach it, named by well-known SID aliases,
since built-in accounts have localised names. Whatever is at that path on install, a folder, a link or
a file, is renamed aside and deleted, never adopted: its creator may hold a handle that rewrites the
ACL. The installer takes no directory choice, so the service binary lands in `Program Files`, and it
stops the app's processes by the path they run from. Before that stop it notes whether this
install's `glitch.exe` or `glitch_vpn.exe` is running in Setup's own session, matched by the
executable's path, so a portable copy is left alone. An app of another person's session is closed
with the rest and not started again in their name; the log says so. After the service is installed
and started, an app that was running is started again with `--after-update`, through the desktop's
own shell (`installer/inno/start_as_desktop_user.ps1`: the `Shell.Application` desktop window's
`ShellExecute`), so it runs as the person signed in and unelevated however Setup was started,
an already elevated shell included. With no desktop shell in the session nothing starts and the
log says so. A silent update over a running app brings it back the same way; over a closed app, and
on a silent first install, nothing starts. The last page offers to launch Glitch, ticked, on a
first install and on an update whose app was not running (`postinstall nowait skipifsilent` through
`explorer.exe "<path>"`, which opens it in the desktop's session; Inno's `LaunchProgram`). The
offer is hidden only when the installer really started the app, not merely when it was running.
`ChangesAssociations` is `yes`, so Setup ends by telling Explorer to read its icons again: an update keeps the
executable's path, by which Explorer caches the icon. A button pinned to the taskbar keeps the old one
until Explorer starts again or the PC restarts (seen in the virtual machine, 2026-12-17); Setup does not restart
Explorer for it.
`RestartApplications` is `no`: the process was ended before the files are copied, so Restart
Manager has nothing to bring back. On an update the welcome page says a running app will close and
open again (`UpdateWelcome`, in each installer language). Before the service starts, on a first install
and on an update, the installer runs `sc sidtype GlitchVpnCore unrestricted` and `sc config
GlitchVpnCore start= auto depend= BFE`, and logs each result. The service's own SID is in its token
only after a start with that type, and the kill switch's boot-time filters are handed over from BFE.
The Start menu item that turns the kill switch off runs `glitch_vpn_core_service.exe repair` as
administrator. Its name in each installer language is the `KillSwitchOffItem` message.
The uninstaller stops the hotspot first, while the core still blocks its devices: where the plugin's saved file
`%LOCALAPPDATA%\glitch_vpn_core\hotspot-saved.bin` is there, it runs `glitch.exe --stop-hotspot` for at most fifteen
seconds (`docs/map/platform.md`, the hotspot's bullet), logs the result and goes on whatever it was. It asks once more, while
the file is still there, after it has ended the app. Elevated with another account's credentials it finds no file and
leaves the hotspot running: the uninstaller has no step that runs as the desktop's user, and the hotspot has no watcher
of that account's own as the proxy has. Windows' Mobile hotspot settings turn it off. (An update does not do this: the file stays, a
running hotspot goes on, and the next start of the app adopts it.) Then it runs
`glitch_vpn_core_service.exe repair` while the service binary is still there, so the kill switch's persistent and boot-time filters do not outlive it. The result is
logged, and a failing repair does not stop the uninstall. It then ends the app's processes
by the path they run from: a close request only hides the window to the tray, and the
process would keep its files. The system proxy's helpers, the same executable, go last in an update and in an
uninstall, with five seconds to put Windows' proxy setting back (`docs/map/platform.md`, *The system proxy*), and none
of them counts as a running app to start again. Setup, once its files are in place, and the uninstaller, silent or
not, then run `glitch.exe --restore-system-proxy` once for the account they run as, for at most fifteen seconds: a
watcher that died left its record, and a copy that still runs, a portable one, keeps its setting. Setup never runs the
executable it found: it may be a version that does not know the switch, or nobody's it can vouch for. Another account's registry is never opened, since an elevated process following links in it
would write with an administrator's rights; that account's own watcher restores it. The uninstaller removes the
current user's Run entry, both names the app writes (`Glitch` for a release build, `GlitchDebug` for a debug
build), then stops and deletes the service and the home. The key `HKLM\SOFTWARE\glitch_vpn_core`, where the service
publishes its pipe names, is the service's own to delete when it stops: LocalSystem alone may write it.

After the standard question the uninstaller shows a window of its own with one button and a box that starts empty,
«Delete servers, subscriptions and settings too» (`DeleteUserData`, in each installer language). It is not a second
Yes and No: the two windows differ in width, so two presses on one place would answer both. Ticked, it removes
`Glitch` under `app.glitch.vpn` and `app.glitch.vpn.debug` in the
running account's `%APPDATA%` and `%LOCALAPPDATA%`, each parent folder only when it is then empty, and
`HKCU\Software\Glitch` with its `Debug` subkey, and the folder of the hotspot's saved file once the stop has put the settings back and deleted
the file; a file still there is the only copy of the person's own name and password, and stays, with the reason in the log. The database's key goes with its folder. `HKCU\Software\Glitch` also stays while its `SystemProxy` record does: a portable copy
that is connected needs it. A silent uninstall does not ask and keeps everything. An uninstaller elevated with
another account's credentials resolves those folders to that account, so `desktop_user_is_current.ps1` compares it
with the owner of the session's desktop shell, and when they differ, or cannot be told apart, nothing is asked and
nothing deleted. The uninstall removes `glitch://` where the installer wrote it.
An update over the proprietary layout removes `glitch_vpn.exe`, `libxrayawg.dll` and
`glitch_vpn_core_plugin.dll`.

A change to the `.iss` is checked by installing it, and `.github/workflows/installed.yml` does that on GitHub's Windows.
`integration_test/installed/installed.Tests.ps1` (Pester) asks the shipped app from outside, through `curl`, the
registry and a packet capture: an update and an uninstall that use Windows' own modules alone; on each engine an update over a connected copy, the service and the app killed, a route
and the adapter of the tunnel taken away, a ping of the WireGuard server in use, an uninstall; then the system proxy
given back. Before those, subscriptions update with Kill switch on and no VPN. One update goes through the
subscription's own server, another starts by itself through a chosen server, and a press brings a list through
AmneziaWG. Connect, turning off the switch and ending the app each cut a download short. The VPN servers run
on the runner itself, where the capture sees nothing. The checks read which process holds the connection and
which files the AmneziaWG server gave. Only the VLESS servers answer for `provider.glitch.test` and `slow.glitch.test`.
A lookup of either name on the network would show in the capture. The AmneziaWG download uses an IP address.

Only a press on Update in the question lets a list past the switch. That list is a file of the commit under
test on `raw.githubusercontent.com`. Only for that list, if the app offers Try again, the check logs the toast
as a workflow warning, presses Try again once and answers the question again. The capture is checked between
the two permissions too. The record holds the toast, the open downloads and their last answers. The workflow
keeps the capture and converts it even if the checks stop early.

After those checks, a server given by a name connects on each engine with Kill switch on, where the adapter's
only DNS server is a program on the PC and where the network's gives a
false address first: the runner takes the addresses of `a.root-servers.net` and of `8.8.8.8`, and `named_server.dart`
listens at both.

Then, with Kill switch off, what was open before Connect is watched on each engine: `older_connections.py` keeps a TCP connection
and a connected UDP socket to 1.1.1.1 and one connection to the local network. Within 4 seconds of Connected nothing more
of the first two leaves by the adapter and each goes on through the VPN, the local one never breaks, and after Disconnect
the UDP port reaches the internet again.

On each engine with Kill switch on, the capture runs from before the switch goes on
until after the uninstall, and `tool/qa/kill_switch/leaks.py` says what counts as a leak. `seed.dart` beside the
checks is the copy a person already uses, with a rule that sends the runner's own way to GitHub directly: GitHub
cancels a job whose runner is out of reach for over a minute, so a check keeps the VPN off for less than that.
`steps.ps1` holds the verbs, 80 lines at most.

A core and a plugin that are not released run there, once their branches are on GitHub, by the branch's top commit, "Try the next
plugin in CI": it names the plugin in `pubspec.yaml` by its commit and adds a job to `installed.yml` that builds the core's two
Windows files from its commit. It goes before the merge, and the release takes its place.

The workflow runs on a pull request that touches the paths it lists, and `release.yml` runs it over the installer of
the release, whose draft waits for it. It never runs on a PC in use: it cuts the internet and changes the system
proxy. Its limits, 25 minutes and 12 for the checks, are not raised: a check that does not fit replaces another. The
first failure ends the checks. A release that GitHub's runner failed goes on by a re-run of the failed jobs of its own
run: a run of the workflow by hand checks an installer it built itself, and lets no draft through. Its records are the
`installed-records` artefact.

### Commands

```sh
flutter build apk --release --flavor github --split-per-abi --target-platform android-arm,android-arm64,android-x64
flutter build appbundle --release --flavor play --target-platform android-arm,android-arm64,android-x64
flutter build windows --release
```

The Android builds name the three ABIs the core ships for (armeabi-v7a, arm64-v8a, x86_64). A build
for any other ABI would install and fail to load the core. The GitHub release carries one APK per ABI,
since the core is about 70 MB in each, and one universal APK with all three for whoever does not know their ABI or
passes the file on. The first command builds it too, as `app-github-release.apk`, without naming it in its output;
Play splits the AAB by itself.

The Inno script compiles with `ISCC.exe` (`AGENTS.local.md` says where it is); from Git Bash its
`/D…` and `/O…` options need `MSYS2_ARG_CONV_EXCL='*'` (`windows-host`).

### What CI runs

`ci.yml` runs `test/features` on Linux in parallel with the generators, analysis and the rest of the
ordinary tests. `tool/ci_tests.py` assigns every tracked `*_test.dart` under `test/`, including files
directly under it and new directories. The required `Analyze and test` job checks that scope and both
Linux jobs succeeded. Only a change of pages and documents may skip the feature job.

The analysis job runs `flutter pub get`, `build_runner` and `slang`, then
`git diff --exit-code` (a generated file left stale fails it), `flutter analyze`,
`dart run tool/areas.dart --check` and its share of `flutter test`. It also holds
`docs/map/design-index.md` to the pages (`tool/design/design_index.py`), probes them
(`tool/design/probe_page.py`) and checks the agent roles, usage journal and CI scripts.

`Engines` on Linux fetches the pinned core and an Xray by their checksums, builds the AmneziaWG server
of `tool/awg_server` and runs `test/engines`, where a skipped test fails it. A large geo file and subscription updates
share one WireGuard or AmneziaWG tunnel as the app's relay clock advances past the idle limit. With Auto chosen
from 4,000 servers, the check measures time and the app and core's combined resident memory. It counts servers
in each ping run, eight together, up to 48. Six silent runs can take 30 seconds on their own.
`test/data/net/download_routes_test.dart` advances its own clock to check that Auto stops at 30 seconds
even with servers left to ask. The separate limit before a question is eight servers.
`Goldens` runs `test/golden` on Windows, where the images are drawn. It also runs the two database key
suites that exercise DPAPI and Windows paths, and `windows/tests/run.ps1`, the runner's own tests in
C++, which change no setting of the machine.
The Kotlin tests (`:app:testGithubDebugUnitTest`) run in the Android job of the scenarios, which has built the app
already.

A change of the design pages and documents alone runs neither the generators, the analyzer nor a
Flutter test, and no scenario. Both required jobs still report. `tool/ci_scope.py` decides, and holds the one
list of those paths. A path
joins it only when no test, generator or build reads it; anything else, in doubt too, runs everything,
as a run by hand always does. A pull request is compared as a whole, its merge commit
with that commit's base; a group in the merge queue is compared with `main`, so the code queued ahead of
it counts as its own.
Only a pull request's head is checked, not each of its commits (B-0684, the person, 2026-12-09).
Flutter is pinned to 3.44.6. No secrets, no upload; forks run it as it is. The workflow's
permission is `contents: read`.

`Scenarios on Android` and `Scenarios on Windows` run `integration_test/`: what a person does with the app, on a
real session, against servers of the test's own. Two on Android also open one page of the internet,
`http://1.0.0.1/cdn-cgi/trace` of Cloudflare, tried twice, to see what leaves past the VPN: where it does not answer,
the job is red and is run again. Each scenario is one file, and one `flutter test` on Windows, where
a second does not start in the same command. The step has 8 minutes and `integration_test/support` 300 lines; neither
is raised: a new scenario that does not fit takes the place of one that a lower test now holds. `@TestOn('android')`
in a file keeps it off Windows. Each job fails when fewer ran than it listed, so a scenario that waits for the app
waits on the branch that makes it pass, not under `@Skip`. The ruleset does not require them, nor `Engines`: a group
of the queue where one of them is red still merges, and a tag on its commit is refused.

`The Android app from outside` runs `integration_test/outlives/`: what a scenario cannot see, since it ends with the
app's process. The app under test is a release build of the tree under an id of its own (`-P outlives=true`), and
Patrol presses it from the scenarios' app beside it, while Android's own commands crash it, end it and install it
again. It is not the APK a release offers: x86_64 alone, signed with the debug key, and its update is the same build.
The step has 10 minutes, `installed_glitch.dart` 330 lines, and the ruleset does not require it. It is Android 13, as on
the phone where the tile's failures were seen, and what only a phone shows is asked of one (`docs/map/platform.md`, *Tests*).

Nothing runs on `main` itself: the queue's run is the one on the commit it puts there. No job, a release's neither,
keeps a cache: each branch would save its own copy, up to 5 GB, in the 10 GB a repository has.

### Branch protection

These calls protect `main` on `glitch-vpn/glitch`. Nothing in this repository runs them. GitHub
refuses a ruleset on a private repository of a free organisation, so the ruleset goes on when the
repository turns public; the merge settings already hold.

The repository accepts only a rebase merge, so history stays a line of the commits as written:

```sh
gh api --method PATCH repos/glitch-vpn/glitch \
  -F allow_merge_commit=false \
  -F allow_squash_merge=false \
  -F allow_rebase_merge=true \
  -F allow_auto_merge=true \
  -F delete_branch_on_merge=true
```

One ruleset on `main` requires the CI jobs `Analyze and test` and `Goldens`,
a linear history, and no force-push and no deletion. A pull request is required and needs no
approving review, so the checks alone let it merge. A green pull request enters the merge queue
(`gh pr merge --rebase`), which rebases it onto `main` with the pull requests ahead of it and runs the
two jobs on that group (`merge_group` in `ci.yml`) before `main` moves; a pull request that no longer
rebases cleanly leaves the queue and is rebased by hand (the person, 2026-12-09).

```sh
gh api --method POST repos/glitch-vpn/glitch/rulesets --input - <<'EOF'
{
  "name": "main",
  "target": "branch",
  "enforcement": "active",
  "conditions": {
    "ref_name": {
      "include": ["refs/heads/main"],
      "exclude": []
    }
  },
  "rules": [
    {
      "type": "pull_request",
      "parameters": {
        "required_approving_review_count": 0,
        "dismiss_stale_reviews_on_push": false,
        "require_code_owner_review": false,
        "require_last_push_approval": false,
        "required_review_thread_resolution": false
      }
    },
    {
      "type": "required_status_checks",
      "parameters": {
        "strict_required_status_checks_policy": false,
        "required_status_checks": [
          {"context": "Analyze and test"},
          {"context": "Goldens"}
        ]
      }
    },
    {"type": "required_linear_history"},
    {"type": "non_fast_forward"},
    {"type": "deletion"},
    {
      "type": "merge_queue",
      "parameters": {
        "merge_method": "REBASE",
        "grouping_strategy": "ALLGREEN",
        "max_entries_to_build": 5,
        "min_entries_to_merge": 1,
        "max_entries_to_merge": 5,
        "min_entries_to_merge_wait_minutes": 0,
        "check_response_timeout_minutes": 60
      }
    }
  ]
}
EOF
```

### The core's and the plugin's `main`

`glitch-vpn/libglitchcore` and `glitch-vpn/glitch_vpn_core_plugin` take the same settings and ruleset as
above, with their own required checks. The core requires `Core CI`, a job that answers for every other:
a pull request runs gofmt and the module notices check, and the queue's `merge_group` run runs everything,
two groups at a time at most (`max_entries_to_build`). That is the core's whole gate, so nobody starts a run of their
own before it (2026-12-25). The plugin requires `Analyze and test` and
`ffigen bindings match pinned header`, which run on the pull request and on the group.

The queue's run is the only one on the commit it puts on `main`. The core's release workflow runs no
tests: it builds a tagged commit only if that commit has a successful `merge_group` run of `ci.yml`, as
the app's does (*Channels*).

## Map

Areas: `docs/map/areas/release.yaml`.

### Where it is

- `.github/workflows/ci.yml` — the checks on every pull request, every group of the merge queue and by
  hand; it needs no secrets. See *What CI runs*.
- `tool/ci_scope.py` — which of those checks a change needs; `tool/test_ci_scope.py` holds it to the
  cases that must run everything.
- `tool/ci_tests.py` — which job runs each test. `tool/test_ci_tests.py` checks coverage and overlap.
- `.github/workflows/release.yml` — the release workflow; `.github/ISSUE_TEMPLATE/`.
- `releases/` — the notes of each version; `tool/release_files.dart` and its test.
- `tool/release_sources.py` — the corresponding source archive and its tag and commit metadata.
- `android/app/src/github/AndroidManifest.xml` — the `github` flavour's manifest.
- `installer/inno/glitch_vpn.iss`.
- `NOTICE.md`, `TRADEMARK.md`, `LICENSE`, `assets/LICENSE`, `assets/icons_src/NOTICE`,
  `assets/icons_src/LICENSE`, `assets/licenses/`, `README.md`.

### Talks to

- platform — the manifest's `applicationId` and the Windows runner's resources are what the stores
  and the installer ship.
- vpn — the plugin's `libglitchcore_version` decides which core a build carries, and so what
  `NOTICE.md` says.

### Tests

`flutter test test/tool/release_files_test.dart` covers the notes tool. The workflow runs on GitHub
(`actionlint` reads it), and the installer is checked by installing it.
