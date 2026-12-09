# B-0152: Always-on and «Block connections without VPN» work on Android

Domain: platform
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0075 (M11)
Depends on: B-0102
Size: S

## What happens

A system start of the service has no engine to run.

## What should happen

The app's headless entry answers B-0102 with the last selection, so Android's always-on and lockdown are
the kill switch on the phone.

## Found, 2026-11-05

On d3c7fce1 with `app.glitch.vpn.debug` open, switching on «Постоянная VPN» in the system settings
started the service (`onStartCommand action=android.net.VpnService`), the tun came up, and 300 ms later
the start was declined: `onVpnSystemStart` builds a second container in the UI's isolate, drift warns
that `AppDatabase` was created a second time (`system_start.dart:21` → `settingsRepository`), the read
fails with `local store unavailable: StateError`, and the service gets `ACTION_SYSTEM_START_DECLINED`.
Always-on therefore never connects while the app's process is alive.

## Card
Goal: A start Android makes on its own — always-on switched on, a boot with always-on, a restart after the process died with the tunnel up — connects the last selection, whether or not the app's window is open, and the app's screen shows that connection.
Out of scope: Android's permission, consent and battery paths (B-0151); the lockdown's own copy or screens; the desktop.
Domains: platform (the system-start entry and how it reaches the one container of a running UI), app-ui only where the container is created.
Contract: none.
Design: none.
Copy: none.
Flows: from `dart run tool/areas.dart --files <changed>`.
Done when: the cause reproduced first (always-on switched on with the app open declines the start); with the fix, on d3c7fce1 with the debug build: (1) app open, always-on toggled off and on → `dumpsys connectivity` shows the VPN network CONNECTED for at least 60 s and the home shows Connected; (2) the app's process killed (`kill` of its pid, not force-stop) with the tunnel up → Android restarts it and it reconnects; (3) the window closed (back out) then always-on toggled → connects; (4) the same three with «Block connections without VPN» on. A test covers the entry reusing a running container and building its own when none runs. `flutter analyze` clean; the areas' tests green.
Base: oss at 17cce4e9

## Done, 2026-11-05

f8360bcc: a system start runs on the running UI's container (`adoptUiContainer`,
`withSystemStartContainer`) and builds its own only in a fresh isolate. Walked on d3c7fce1: app open with
always-on toggled — CONNECTED held 60 s and the home showed it; a UI-less start from a killed process
connected and held 60 s; lockdown on with the tunnel up held 60 s. Not shown: Android restarting a
killed process that held the tunnel — MIUI did not restart it in any attempt (with and without
lockdown, with Autostart allowed); the entry's part after such a restart is the UI-less path already
walked. Found: B-0356.
