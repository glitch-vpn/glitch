# B-0152: Always-on and «Block connections without VPN» work on Android

Domain: platform
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0075 (M9)
Depends on: B-0102
Size: S

## What happens

A system start of the service has no engine to run.

## What should happen

The app's headless entry answers B-0102 with the last selection, so Android's always-on and lockdown are
the kill switch on the phone.
