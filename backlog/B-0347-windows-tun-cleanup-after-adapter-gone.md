# B-0347: A Windows disconnect may look up the adapter after it is gone

Domain: vpn, platform
Kind: defect
Weight: gets in the way
Found: 2026-11-05, the B-0246 spike, read from libglitchcore main b642655 (not verified)
Related: B-0246

## What happens

Suspected from the code: wireguard's tun `Close` removes the Wintun adapter before `cleanupTun` looks it
up by name, so a disconnect may wait about 10 s and leave the server's /32 and the LAN routes on the
physical interface.

## What should happen

A disconnect removes every route it added, promptly.

## How to see it

Elevated Windows walk: connect on xray, disconnect, time it and read `route print` for the server's /32.

## Notes

The spike runs `cleanupTun` before closing the device.
