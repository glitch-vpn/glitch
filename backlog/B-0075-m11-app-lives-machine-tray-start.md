# B-0075: M11: The app lives on its machine: tray, start at sign-in, permissions, links from outside

Domain: platform, app-ui, copy, release
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none, B-0697

## Goal

What the app does outside its window, on Windows and Android.

## Done when

UC-03 and UC-05 pass on Windows; Android's permission, battery and always-on paths are walked on the
phone, MIUI included; B-0042 is closed.

## Depends on

B-0102, B-0103.

## Cards

- B-0147 What closing the window does, and the tray's menu
- B-0042 The tray, autostart and the update check are not built
- B-0148 The app starts at sign-in
- B-0149 About checks for updates on a tap
- B-0150 The OS hands a link to the running app
- B-0151 Android's permission, consent and battery paths
- B-0152 Always-on and «Block connections without VPN» work on Android
- B-0153 The notification speaks the user's language
- B-0154 Elevation on a machine without the service
- B-0034 The desktop window opens at the simple frame and grows when the setting arrives
- B-0035 The desktop header's top corners are square where the design rounds them
- B-0062 The window's size depends on a window_manager check that is named backwards
- B-0186 The pages draw the kill switch setting in Settings › Connection
- B-0187 The user turns on the kill switch on Windows

The walk runs in the Windows virtual machine of B-0697, never on the host.

## Progress, 2026-12-09
Where M11 stands at the end of the day, for whoever continues:
- **The core's `main`, untagged** (the person, 2026-12-09: no tag before a walk on a local build): B-0694 (the IP
  lookup waits for its goroutines) and B-0147's service stop (the service stops a session whose app's event pipe stays
  closed for 10 s; reviewed three times, every finding fixed). v0.2.44 is still the latest tag.
- **B-0179, the Windows kill switch in the core**: branch `b0179-wfp-killswitch` of libglitchcore, three commits (shared
  WFP declarations; the kill switch as the revised plan says — `SetTrafficBlock`, event 601, persistent and boot-time
  filters, `repair`, the per-service SID as the hard permit; docs) and a third round running on the re-review's
  findings (a result code for «the service needs a restart», the last good spec, a re-sync after `repair`, 601 on every
  change). Next: review that round, push to the core's `main` without a tag.
- **B-0187, the kill switch in the app**: its card lists what the installer must do (sidtype, `depend= BFE`, `repair`
  before uninstall, the Start-menu item running `repair`) and that the app draws the switch from event 601. The design
  and the strings are B-0186 (pull request #13). Built after B-0179 is on the core's `main`.
- **B-0151, Android's paths**: branch `b0151` — the approved design, the strings in six locales, a first build and a
  second round running (OM16 by the process exit reason, the battery fallback, the VPN status row's On/Off, goldens).
  Left: the K51 frames GM2, GM3, GB1 back to the designer (only VPN access under the switch, q160); OM14 and OM15 wait
  for the plugin.
- **The plugin**: branch `revoke-source` of glitch_vpn_core_plugin — the disconnect handler told whether a revoke or the
  notification's Disconnect stopped the tunnel (OM15, TV166). Next on it: report why the VPN consent closed — at once,
  because another app is always-on (OM14), timed natively from the consent's start to its result, since the activity is
  paused even when the consent never draws.
- **The walks**: B-0697's virtual machine (it waits on the person joining «Hyper-V Administrators») takes B-0179/B-0187
  with a reboot and an uninstall, B-0147's UC-05, B-0148 and B-0154; the Redmi takes B-0151 with the plugin through a
  `pubspec_overrides.yaml`. After the walks, one release: the core tagged, the plugin bumped to it and tagged, the app's
  pin raised in the pull request that closes B-0151 and B-0187.
- **Questions**: none open on the questions page.
