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
