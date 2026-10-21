# B-0099: The Windows build carries the service binary

Domain: vpn, platform
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0015
Milestone: B-0068 (M2)
Depends on: nothing
Size: S
Lands in: glitch_vpn_core_plugin, then a new ref here

## What happens

The core's release zip already holds `glitch_vpn_core_service.exe`
(`build/windows/.../libglitchcore/v0.1.2/ffi/windows/`), but the plugin's `windows/CMakeLists.txt` lists
only `libglitchcore.dll` and `wintun.dll` in `glitch_vpn_core_bundled_libraries`, so the service never
reaches the runner's folder or the installer.

## What should happen

`glitch_vpn_core_service.exe` is added to `glitch_vpn_core_bundled_libraries`.

## Done

In `glitch_vpn_core_plugin` main, 2026-10-21 (d438d5a to 7310b8f, lane P1); the app follows when it pins the plugin (B-0087).
