# B-0227: mihomo on Android fails to start without a geo assets directory

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-21, plugin lane P2 on the phone
Related: B-0101, B-0102, B-0103
Milestone: B-0068 (M2)
Size: S
Lands in: libglitchcore

## What happens

«home dir: mkdir /data/local/tmp/glitch_vpn_mihomo: permission denied»: without `geoAssetsDir` the
home falls back to `os.TempDir()`, `/data/local/tmp` (`internal/core/engine_mihomo.go:189`).

## What should happen

The home is the app's own files directory, passed by the plugin, never the system temp.

## Evidence

2026-10-21, core lane E: the core now refuses a mihomo start with no home directory («no home dir: pass geoAssetsDir, an existing directory the app can write»). The plugin must give mihomo an existing, writable, absolute directory on every Android start: at `initialize()` call `setEnvVar('xray.location.asset', <Context.filesDir>)` once, or always send `opts['geoAssetsDir']` when the caller passes none (the app passes '' with no geo rules, `home_notifier.dart:588`, and the plugin drops it, `glitch_vpn_core.dart:1030,1263`). mihomo writes `cache.db` there. Linux has no default either.

## Notes

The core half is in (core main 9a86e8e: a mihomo start with no home directory is refused). The plugin half is open: lane P3 passes the app's files directory on every Android start.

## Done

core 9a86e8e, plugin 2b58901 — the core refuses a mihomo start without `geoAssetsDir`, and the plugin passes the Android app's files directory on every start when `geoAssetsDir` is unset.
