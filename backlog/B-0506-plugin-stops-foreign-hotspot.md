# B-0506: The plugin's hotspot stop turns off a Mobile hotspot it did not start

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-18, B-0486's app review, `glitch_vpn_core_plugin` v0.2.29 `windows/hotspot.cpp:546` (`Stop()`)
Related: B-0486

## What happens
`VpnHotspotChannel.stop()` reaches the native `Stop()`, which stops whatever Mobile hotspot Windows runs,
whoever started it: a hotspot the user started from Windows' settings goes off if anything calls the
plugin's stop. The app now calls it only while its own hotspot is not off (B-0486's run 4), so the user's
own hotspot is safe there; the plugin's API still allows it.

## What should happen
The plugin's stop acts only on a hotspot it started or adopted (`ours`), and answers so otherwise; the
saved state that marks «ours» is what decides.

## How to see it
Read `Stop()` in the plugin's `windows/hotspot.cpp`; not run live (it would turn off this PC's hotspot).
