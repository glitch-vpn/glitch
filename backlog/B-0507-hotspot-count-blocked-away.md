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

## Taken together with a «trying to connect» state, 2026-11-18

The person's walk of the MAC block (plugin v0.2.31): a blocked phone that tries to join shows in the
device list as connected. Windows associates it below the core's frame filter, so WinRT lists it while
every frame it sends is dropped. The person asked to see that a blocked device is knocking.

The same `present` flag this card needs carries it: the blocked device's row reads that it is trying to
connect while Windows lists it, the app's log gets one line each time it appears (not one per frame),
and the count takes only the devices on the hotspot now. Needs copy (the row's state, the log line) and
a frame on the pages next to HS's blocked row. Not now: the person put it aside the same day.
