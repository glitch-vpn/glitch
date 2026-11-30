# B-0603: The Linux client ships as an AppImage

Domain: release, platform
Kind: idea
Weight: gets in the way
Found: 2026-11-30, the person
Related: B-0190, B-0602
Milestone: B-0078 (After v1)
Depends on: B-0190

## What happens

There is no Linux build to hand anyone.

## What should happen

The person, 2026-11-30: the Linux client is packaged as an AppImage, built from a tag in CI beside the
Android and Windows artefacts, with its licences and sources as the others carry them.

## Notes

An AppImage runs unprivileged, while the tunnel needs the helper running as root (B-0190): the first
run installs or updates the helper's service through the system's privilege prompt (polkit's
`pkexec`), and an AppImage update puts the matching helper back. On a Steam Deck that prompt needs the
`deck` user's password, which a fresh Deck does not have set; the flow has to say so (B-0602).
