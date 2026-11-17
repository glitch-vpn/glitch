# B-0502: Every connect on Windows leaves a new adapter in the system's records

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-17, the hotspot spike (B-0486), phase 3
Related: B-0486, B-0496

## What happens
Windows' ICS store (`root\Microsoft\HomeNet`) holds 169 connections on the person's PC, 152 of them old
«GlitchVPN» adapters: the core creates its Wintun adapter under a new identity on every connect and server
switch and removes it after, so each session leaves a record behind. One of them was left as ICS's public
side and broke the Mobile hotspot until it was cleared.

## What should happen
The core's adapter keeps one identity across connects (a fixed GUID and name per engine), so Windows sees
one connection, not a new one each time.

## Notes
sing-tun creates and deletes the Wintun adapter per session (the fork, `tun_windows.go`). A stable GUID is
also what lets ICS share the tunnel's adapter for the hotspot (B-0486), which a deleted adapter cannot be.
