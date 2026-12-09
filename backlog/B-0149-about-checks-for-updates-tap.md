# B-0149: The app tells the user a new version is out, on every install

Domain: platform, release
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0649 (M13)
Depends on: B-0058
Size: S

## What happens

There is no update check.

## What should happen

About › Check for updates reads GitHub Releases, and nothing else, when the user taps it.

## Notes

Decided by the person on 2026-10-20 (D-2): the check runs only on a tap. It is not traffic the app
starts on its own, so CLAUDE.md's list does not change.

## Decision, 2026-12-03 (replaces D-2)
The person: the app checks for a new version on its own, with a switch in Settings, on by default (D-2,
2026-10-20, allowed a check only on a tap). Why: someone who installed the APK or the Windows installer would
otherwise never learn of a security fix. The install's source decides what the window offers: a Play install
(`getInstallSourceInfo`, `com.android.vending`) opens the app's Play page; an APK from GitHub or the Windows
installer opens the release. Play's own in-app update library (Play Core) is not used: its terms are not
GPL-compatible. CLAUDE.md's list of the traffic the app starts on its own gains this one request.

## How a release describes itself
One structured source in the repository per release (version, a security flag, short notes in the six
locales), from which CI writes three things: the GitHub release's body for people, a `release.json` asset for
the app, and Play Console's «What's new» per locale (fastlane's metadata layout). The app reads
`https://github.com/glitch-vpn/glitch-client/releases/latest/download/release.json` — the asset's address, no
GitHub API — at most once a day. The JSON carries whether the version is available on Play yet (set when
Play's staged rollout reaches everyone), so a Play install is not told of a version Play does not offer.
Nothing installs by itself: the window links out; the APK and the installer are signed.

## Cards
- design: the «new version» window (phone, tablet, TV, desktop), its security variant, the Settings switch,
  About's row with the version and «Check now».
- copy: the window's strings; the release notes' source format in six locales.
- release: the notes' source, CI writing the body, `release.json` and Play's «What's new»
  (`docs/map/release.md`, which says today an update check reads GitHub Releases though none is built).
- code: the install's source, the daily check and its switch, the window, About's row; CLAUDE.md's traffic list.

## Release notes for a security fix
A version that fixes a security issue says so — «fixes a security issue» — and nothing of how: the notes, the
GitHub body, `release.json` and Play's «What's new» name no vulnerability, its place or its trigger until most
users have updated, since a description is a recipe against those still on the old version. The details go in
a later release's notes or an advisory. (The coordinator, 2026-12-04, from the design round's sample text.)

## Design approved, and self-update, 2026-12-04 (q104)
The person approved K47 (the window, About's row, the corner cases) and chose self-update for the GitHub build:
installing an APK by hand on a TV is not something a user does. So: two Android build flavours — Play (never
installs; opens Play) and GitHub (downloads the release's APK on «Update», checks its SHA-256 from
`release.json`, hands it to Android's installer; declares `REQUEST_INSTALL_PACKAGES`, which the Play flavour must
not). Self-update on every Android form factor of the GitHub flavour, not only the TV. Android refuses an update
signed with another key, which is the main guard; the hash catches a broken download. The first update asks the
user to allow installs from the app (a settings path to draw for the TV). Windows keeps opening the release
until the tray (B-0042). The download starts on the user's tap, so CLAUDE.md's traffic list does not change.

## Self-update approved, 2026-12-04 (q105)
The person approved the self-update frames (VM1, VM13–VM19, TV141, TV144–TV147) and the coordinator's addition:
an Android update kills the app's process and with it the tunnel, so if the VPN was on before the update, the
app connects again after the install by itself (Android's «package replaced» broadcast) — a TV updated at night
is not left without the VPN until morning.

## Cards (code), 2026-12-04
The design is approved (K47, flow V). Build order:
- release — the notes' source in the repository (per version: the version, the security flag, short notes in
  six locales, whether Play has the version); CI writing the GitHub release's body, the `release.json` asset
  (with each APK's SHA-256) and Play's «What's new» per locale (fastlane's metadata layout); two Android flavours,
  `play` and `github`, the `github` one alone declaring `REQUEST_INSTALL_PACKAGES`; `docs/map/release.md` and the
  `release` skill.
- app — the daily check (once a day, the K46 «App updates» switch, the release asset's download address, no
  identifier; the Android background job runs it too, q97) recording `newVersion` through `NoticeRepository`; the
  window (K47) once per version, by install source; About's row with «Check now» and its states.
- platform — the GitHub flavour's self-update: download with progress and Cancel, the SHA-256 check, the first
  «allow installs» step, Android's installer, the failures; after the install, if the VPN was on, connect again
  (MY_PACKAGE_REPLACED) — after B-0651 (b), which also touches MainActivity and Gradle.

## Decisions in the build, 2026-12-04 (the coordinator)
- The install source is read from `package_info_plus`'s `installerStore` (`com.android.vending` for Play), which the
  app already depends on and which works in the background run, where the activity's channel does not exist; no
  platform call of its own.
- Dismissing the new-version notice in the centre hides the notice, not the fact: About still reads «1.4.0 is
  available» while a newer version is known, since About answers «is there a newer version», not «is there a
  notice».
- The window showing a version marks that version's notice read (K46: a notice already seen arrives read).
- The stored switch is `app_settings.app_update_checks` (default on), which Settings › Notifications' «App updates»
  binds to.

## State, 2026-12-04 evening
Merged on oss: the daily check, the window (K47) over Home and on the TV, About's row, the background job's check.
The GitHub flavour's self-update (download, SHA-256, `PackageInstaller`, the reconnect on `MY_PACKAGE_REPLACED`,
`size` in `release.json`; built by Antigravity, reviewed by Claude, security sound) is in its last round: both
centres' Update open the window rather than a page. The walk `AF-02/self-update-reconnect` needs a release on the
repository to download from, so it waits for the first release (a test release will do).
Later the same evening the self-update merged (8fead692c): both centres' Update open the window, for the newest
known version only, and the self-update installs exactly that version; the receiver reads and clears the reconnect
flag itself and the worker retries a failed connect twice. Left: the walk `AF-02/self-update-reconnect`, which
waits for a release to download from.

## The walk's release, decided 2026-12-06 (q120)
The person: walk `AF-02/self-update-reconnect` before the first release, through a public sandbox repository the
coordinator makes with `gh` and deletes after the checks. A local test build
(never committed) points the update check at the sandbox; the sandbox's release carries a higher version.

## Walked, 2026-12-06
`AF-02/self-update-reconnect` through a public sandbox repository (made and deleted by the coordinator with `gh`), with
local debug builds pointed at it: the update window, the download through the tunnel, the SHA-256 check and
`PackageInstaller` worked on both devices. On the Mi TV Stick the tunnel came back on its own about 27 s after the
replace, on the same server, without the UI (`PackageReplacedReceiver`, «Post-update reconnect completed»); the stick has
no Always-on screen, so run 2 was not walked there. On the MIUI phone it did not come back, with or without Always-on:
MIUI refuses to start the app for `MY_PACKAGE_REPLACED` while its Autostart is off (B-0672). On the TV the window shows
nothing for minutes between the download and the installer, and whether a remote confirms Android's installer dialog
is the person's to check (B-0673). The walk's TV wait is now about 40 s.

## Done
Built and merged on 4 Dec 2026 (the daily check, K47 over Home and on the TV, About's row, the background job's check,
the GitHub flavour's self-update: `8fead692c` and before) and walked on 6 Dec 2026 as above. What the walk found is filed
on its own: B-0672 (MIUI keeps the VPN down after an update) and B-0673 (the TV's silent minutes before the installer).
