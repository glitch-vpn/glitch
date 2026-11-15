# B-0076: M10: A build anyone can install, from a tag, with its sources and licences

Domain: release, repo, platform, app-ui
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none

## Goal

A tag produces every artefact, and the repository is ready to be public.

## Done when

A `v1.0.0` tag builds the APK, the AAB and the installer in CI, uploads the AAB to Play's internal track
and drafts the GitHub release with checksums and the corresponding sources of the combined work; a fork
with no secrets builds cleanly (UC-08); the repository is ready to be public. Windows ships unsigned
(B-0171).

## Depends on

B-0099.

## Cards

- B-0016 No CI workflow checks a change
- B-0014 The release workflow still builds the proprietary app's layout
- B-0015 The installer takes the service binary from a folder that no longer exists
- B-0155 Android builds are signed for Play
- B-0156 The Play listing
- B-0157 A release carries the sources of its combined work
- B-0158 The app shows its open-source licences
- B-0159 Every dependency's licence is checked, and none phones home
- B-0037 A tracked Windows shortcut names a developer's home directory
- B-0038 Happ's own documentation is tracked here without a known licence
- B-0039 Untracked folders in the checkout that nothing ignores
- B-0160 Cut v1.0.0
- B-0161 A core change reaches users on a known path
- B-0162 Remnawave's subscription page knows Glitch

From M2 (2026-11-15): the installer creates `%ProgramData%\GlitchVpnCore` elevated with a SYSTEM/Administrators-only descriptor (taking ownership of a pre-existing one), so a standard user cannot plant it before the service's first run; the plugin ref and the installer's service move together (the reviewed pipe change makes old and new DLL/service refuse each other); the uninstaller deletes `HKLM\SOFTWARE\glitch_vpn_core`.
From M2 (2026-11-16): B-0197 (private), the work on the history, is done once v1.0.0 works end to end
and before the repository is public.
