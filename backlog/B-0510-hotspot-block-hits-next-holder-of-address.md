# B-0510: A device given a blocked device's old address is cut off until the next poll

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-18, the review of the core's per-device block (libglitchcore 61c88ba)
Related: B-0486, B-0507

## What happens

The hotspot keeps blocking a device that left by the IPv4 address it last had, unless a device it lists
now holds that address (`vpn_hotspot_channel.dart:820-827` at plugin v0.2.30). It learns of a new holder
only on its next 3 s poll, and only once WinRT reports that device's address. ICS may lease the address
to another device first, and that device then has no internet until the plugin drops the block.

The core's block drops what is forwarded to the address, which has worked since 61c88ba; before that it
matched nothing, so this had no effect.

## What should happen

A block follows the device, never an address another device now holds.

## How to see it

Block a phone, take it off the hotspot, join a second device and see whether it is given the same
address (ICS keeps leases for a while, so this needs a lease to expire or the pool to wrap).

## Notes

A block by MAC would follow the device, but a MAC frame filter cut the phone off Wi-Fi altogether in the
measurement on 2026-11-18 (B-0486, «Second walk»). Reading the ICS lease table to tie an address to a
MAC is another way.
