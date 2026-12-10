# B-0187: The user turns on the kill switch on Windows

Domain: platform, app-ui, vpn, copy
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0188, B-0697, B-0701
Milestone: B-0075 (M11)
Depends on: B-0179, B-0186, B-0123
Size: M

## What happens

Nothing in the app turns a kill switch on.

## What should happen

The row B-0186 draws, stored and passed to the core on connect; the state it draws while traffic is
held. Walked live, since goldens cannot see it.

## Decision, 2026-12-10 (the person)
In a portable build — the app run with no service installed — the kill switch row is hidden.
Weighed: right; the switch needs the service — the core refuses it without one — and every escape from it (the
Start-menu item, the uninstaller's repair) comes with the installer, so a portable copy could neither hold the block
nor undo it, and a disabled row would promise what the build cannot do. Where the service is installed but not
running, the row stays, disabled, with «The VPN service isn't running» (K15), since starting the service brings the
switch back. What it changes: the app tells «no service installed» from «installed but not running» (the service
manager knows both), and K15's rules say the row is absent in a portable build.

The walk runs in the Windows virtual machine of B-0697, never on the host.

## For the build, from the core's review (2026-12-09)
The core's kill switch (B-0179, on the core's `main` once reviewed, not tagged) needs from the app's side:
- The installer, in both the create and the update branch of `InstallAndStartService` (`installer/inno/glitch_vpn.iss`),
  before starting the service: `sc sidtype GlitchVpnCore unrestricted` and `sc config GlitchVpnCore start= auto
  depend= BFE` — the service's own SID is its hard permit, and it is in the token only after a start with that type.
- The uninstaller runs the service binary's `repair` verb before deleting the service, or the persistent and boot-time
  filters keep the PC offline with no service to remove them.
- The Start-menu item «Turn off Glitch kill switch» runs `repair` as administrator (q121; its wording, q168).
- The app draws the switch from event 601's `on`, never from the request it sent, and words the core's «the service
  needs a restart» refusal.
- The walk runs in B-0697's virtual machine, with a reboot and an uninstall, and measures whether traffic forwarded
  by the host (WSL2, Hyper-V, Docker NAT) escapes the block, which the connect and accept layers do not see.
