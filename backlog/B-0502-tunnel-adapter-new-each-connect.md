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

## Not the current core, 2026-11-17

The hotspot spike's phase 4 counted 153 «GlitchVPN*» records in HomeNet before and after six connects and
disconnects: none added. The adapter's GUID was `{A7DD3E51-E109-8B19-9263-C9109EB82BF5}` every time, ifIndex
66, which is md5("wintun"+"GlitchVPN"), what the fork's `generateGUIDByDeviceName` gives; «GlitchVPNMeta»'s
derived GUID is among the records too. The current core keeps one identity per adapter name; the other
records most likely come from older builds that used random GUIDs. Closed. Clearing stale records belongs
to the hotspot's ICS repair (B-0486), where a stale one broke the hotspot.
