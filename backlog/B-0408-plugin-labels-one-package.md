# B-0408: The plugin labels every installed app to name one

Domain: vpn
Kind: debt
Weight: gets in the way
Found: 2026-11-14, M9's B-0384
Related: B-0384
Lands in: glitch_vpn_core_plugin

## What happens

`InstalledAppsSource.label(package)` asks `appsListing(query: package, includeSystem: true)`; the plugin's
`loadInstalledApps` (`GlitchVpnCorePlugin.kt`) runs `getInstalledApplications(0)` and calls
`getApplicationLabel` for every app before filtering, so each rule's label costs a pass over all apps.

## What should happen

An `appsLabel(packages)` method answers `{package: label}` from `pm.getApplicationInfo(pkg, 0)` on the
background executor, wrapped in `glitch_vpn_core.dart`; the app calls it once per package and drops its
`appsInstalled` pre-check.

## Notes

A plugin release and a pin bump; the app's per-package cache stays.
