# B-0511: A blocked hotspot device sees a «You are blocked» page

Domain: vpn, platform, copy, design
Kind: idea
Weight: cosmetic
Found: 2026-11-18, the person, during the hotspot's walk
Related: B-0486

## What happens

A blocked device's frames are dropped by its MAC (B-0486, «Contract, amended after the block was
measured»): it gets no address and no answer, shows a network without internet and leaves it after a
while. Nothing tells its owner why.

## What should happen

The person's idea: the blocked device opens a page saying it is blocked, the way a public Wi-Fi's
sign-in page opens.

## Notes

What it would take on Windows with ICS, none of it built:
- Let the device through as far as DHCP and DNS, so the MAC block would have to give way to a finer one.
- Answer its DNS ourselves: ICS's own DNS proxy listens on 192.168.137.1 and cannot answer one client
  differently.
- Turn its HTTP connectivity check (Android `connectivitycheck.gstatic.com`, iOS `captive.apple.com`) to a
  page of ours. ICS forwards and NATs that traffic in the kernel, and user mode cannot redirect it; a
  packet driver such as WinDivert (signed, LGPL-3.0, compatible with GPL-3.0) can.
- Serve the page from a web server on the PC that every hotspot device can reach, a new surface to
  review.
Devices with Private DNS (DoT) or an HTTPS-only check would not show it. Weigh against the block as it
is before taking it.
