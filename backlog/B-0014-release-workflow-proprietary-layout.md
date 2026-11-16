# B-0014: The release workflow still builds the proprietary app's layout

Domain: release
Kind: defect
Weight: blocks a release
Found: 2026-10-20, the restructure inventory, `.github/workflows/release.yml`
Related: B-0015, B-0016
Milestone: B-0076 (M10)
Depends on: B-0016
Size: M

## What happens

`.github/workflows/release.yml`, on a `v*` tag:

- initialises git submodules with a `GH_PAT` secret, in every job, though the core is a pinned pub
  dependency and there are no submodules;
- downloads the core with `gh release download` from `glitch-vpn/libglitchcore` and copies it into
  `plugins/glitch_vpn_core/…`, a folder this repository no longer has — the platform builds fetch the
  libraries themselves;
- ends in a `finalize` job that uploads to S3 with six S3 and AWS secrets, though S3 is no longer a
  channel;
- has no job that skips cleanly when its secrets are absent, so a fork's run fails.

`tools/release.dart` and `.env.release.example` are the proprietary builds' S3 uploader and its
environment template.

## What should happen

The workflow builds the APK, the AAB and the Windows installer from a plain checkout, uploads the AAB
to Play's internal track and attaches the APK and the installer to a draft GitHub release; each job
that needs a secret skips cleanly without it. The S3 job goes, and so do `tools/release.dart` and
`.env.release.example` — delete rather than deprecate.

## How to see it

Read the workflow; or push a test tag on a fork with no secrets (UC-08).

## Card
Goal: A `v*` tag builds the APK, the AAB and the Windows installer from a plain checkout, and attaches
the APK, the installer and their SHA-256 sums to a draft GitHub release. A fork with no secrets builds the
same and skips what needs a secret (UC-08). The installer installs the service the build placed beside
the app (B-0015). It creates `%ProgramData%\GlitchVpnCore` elevated, for LocalSystem and the
Administrators alone, taking ownership of a folder that is already there, so a standard user cannot plant
it before the service first runs. The uninstaller removes the service, that folder and
`HKLM\SOFTWARE\glitch_vpn_core`.
Out of scope: signing with a Play key and the Play upload itself (B-0155, B-0156), the sources of the
combined work (B-0157), the cut of v1.0.0 (B-0160).
Domains:
- release: `.github/workflows/release.yml` is rewritten. `tools/release.dart` and
  `.env.release.example` are deleted. Every job that sends anything anywhere except GitHub goes, with the
  S3 job; the report lists each repository secret the workflow no longer reads.
- platform: `installer/inno/glitch_vpn.iss`. The WiX template goes (B-0015).
Contract: none.
Design: none.
Copy: none. The installer's own strings stay as they are.
Flows: UC-04 (install on Windows) and UC-08 (cut a release), for the person in M12.
Done when:
- `ISCC.exe` compiles the script with no `/D` defines against a local `flutter build windows --release`;
- the workflow never uploads to Play from a tag with a pre-release suffix (`v0.0.0-ci.1`), whatever the
  repository's secrets and `ENABLE_GOOGLE_PLAY` hold. The repository has the proprietary app's Play
  secrets, so test tags must be safe;
- the coordinator pushes a test tag and the run builds all three artefacts into a draft release, which
  the coordinator then deletes;
- the installer is reviewed as high-risk (a LocalSystem service). It is not installed on this machine,
  since that needs the person's elevation.
Base: oss at 328b5dd0
