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
  close the app. That it closes on d3c7fce1 is the person's report and was not reproduced here: the shell
  cannot switch components and no tile was tapped.

## Notes

Walk it first, with the VPN connected: whether the app's window closes, whether the process dies, and
whether the tunnel survives (the service is a foreground service of the same process, so a kill would
end it). The dialog's words must be true of what the walk shows. The two sentences are new copy in six
locales through the `copywriter`; the pages draw dialogs as F13.
