# B-0164: Nothing leaks and nothing detects the tunnel

Domain: vpn, platform
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0077 (M11)
Depends on: B-0068
Size: M

## What happens

UC-07 is not walked on every engine and platform, and runs none of the detection checks.

## What should happen

DNS, IPv6, UDP and split tunnelling walked, and the RKNHardening, YourVPNDead and bind-to-tun0 checks
run, per engine and per platform.
