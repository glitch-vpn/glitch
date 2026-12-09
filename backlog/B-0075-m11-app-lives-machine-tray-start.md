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
