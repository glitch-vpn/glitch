# B-0507: The hotspot counts a blocked device that left as on the network

Domain: vpn, app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-18, B-0486's UI review, `lib/features/hotspot/application/hotspot_screen_state.dart` (`devicesOnNetwork`)
Related: B-0486, B-0506

## What happens
A blocked device that has left the hotspot is listed by the plugin with its last name and address
(`VpnHotspotChannel.clients`, `lastKnown.copyWith(blocked: true)`), exactly like one still on the network,
so the screen's count reads «4 of 8» for three devices on the network.

## What should happen
The count holds the devices on the network; a blocked device that left is listed but not counted.

## Notes
Presence lives only in the plugin's private `_seen`. The plugin's `HotspotClient` needs a `present` flag
(or the app a second list); then `devicesOnNetwork` counts `!blocked || present`, and the test «a blocked
device that is away holds no place» uses an away device with an address.
