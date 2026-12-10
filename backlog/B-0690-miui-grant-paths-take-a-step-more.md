# B-0690: On MIUI, the battery and Autostart rows take a step more than they show

Domain: platform, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-08, the coordinator walking B-0688 on the Redmi (MIUI 14, Android 13)
Related: B-0672, B-0688, B-0151

## What happens
Under «Start automatically», two of the rows that open a way to grant do not land where the row promises on MIUI:
- **Battery usage** sends Android's request to ignore battery optimisation. MIUI resolves it to two of its own apps and
  asks «Что использовать?» (Battery details or Power and performance) before showing its per-app battery page.
- **Autostart** opens MIUI's list of every app's Autostart switch, not this app's. The user has to find the app in a
  list of dozens. The Autostart state cannot be set from adb either: `appops set <pkg> 10008 allow` reads back as
  allowed, and MIUI's security center restores it to ignore at the next boot.
- After a reboot the battery row reads «Optimized» for a while: MIUI's `DeviceIdlePolicyHelper` removes apps from the
  power-save whitelist at boot (`removePowerSaveWhitelistApps: [… app.glitch.vpn.debug …]`) and restores them later.
  The boot connect is not affected.

## What should happen
Each row lands on the switch it is about: the battery row on this app's battery page with no chooser, the Autostart row
on this app's own Autostart switch, if MIUI exposes one. The battery row does not read «Optimized» during the minutes
after boot when the user granted it, or says nothing until the read settles.

## Evidence
`adb logcat`, 2026-12-08 17:13–17:29: with Autostart off, `am_broadcast_discard_app … BootCompletedReceiver` and
«Unable to launch app … for broadcast … BOOT_COMPLETED: process is not permitted»; with it on from MIUI's own switch,
the receiver ran 31 s after unlock and the tunnel came up 4 s later. `AutoStartDetailManagementActivity` does not exist
on this MIUI; the list is `com.miui.permcenter.autostart.AutoStartManagementActivity`.

### 2026-12-10, the B-0151 walk on the Redmi (MIUI V140, Android 13)
- Battery usage: the row raises MIUI's own chooser of two battery pages, and both open MIUI's per-app battery page;
  Android's exemption dialog (OM17) never shows.
- Autostart: App info opens, but MIUI V140 has no Autostart switch there, nor under «Другие разрешения» (AmneziaWG's
  page is the same), so OM20's target does not hold on this version.

## Notes
The chooser comes from two activities answering `ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`; naming MIUI's battery
activity directly may skip it, with the standard intent as the fallback elsewhere.
