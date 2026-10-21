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
