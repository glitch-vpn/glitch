# B-0378: Changing the disguise warns that the app will close and the VPN keeps running

Domain: app-ui, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-11-06, the person's walk of the phone build
Related: B-0032, B-0377

## What happens

A tap on an identity tile in Settings switches the launcher name and icon at once. The person says the
app then closes. Nothing says so beforehand.

## What should happen

Before an identity is applied, an F13 dialog says the app will close and the VPN stays on; Cancel leaves
the identity as it is, and the confirming button applies it.

## How to see it

Phone, Settings › INTERFACE › Disguise, tap a tile other than the active one.

## Evidence

- `SettingsMimic._select` calls `selectIdentity` at once (`settings_mimic.dart`).
- `LauncherDisguise.kt` changes each alias with `DONT_KILL_APP`, so the code does not ask Android to
  close the app.
- Seen on d3c7fce1, 2026-11-06, with Marionette tapping a tile of `app.glitch.vpn.debug` while the VPN
  was not connected: the app's window left the screen at once (`mCurrentFocus` became MIUI's launcher),
  and the process stayed (`pidof` returned the same id before and after). So the activity closes and the
  process lives on. Not yet seen with the tunnel up.

## Notes

Walk it once with the VPN connected, to see that the tunnel survives the switch: the service is a
foreground service of the same process, and the process was not killed above. The dialog's words must
be true of what that walk shows.

Design draws the dialog first (an F13, the frame and its two buttons), the person approves it, then the
`copywriter` writes the sentences in six locales, then the screen is built.
