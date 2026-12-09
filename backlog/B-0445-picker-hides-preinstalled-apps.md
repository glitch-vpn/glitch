# B-0445: The phone's app picker hides preinstalled apps such as Chrome

Domain: vpn, platform
Kind: defect
Weight: gets in the way
Found: 2026-11-14, the person, split tunnelling on the phone in Standard
Related: B-0444, B-0401

## What happens

Split tunnelling's app picker on the phone does not find Chrome. The picker lists apps through the
plugin with `includeSystem: false` (`lib/data/vpn/installed_apps_source.dart`, `_listAndroid`), and the
plugin drops every app with `ApplicationInfo.FLAG_SYSTEM`
(`glitch_vpn_core_plugin` `GlitchVpnCorePlugin.kt`, `loadInstalledApps`). A vendor ROM preinstalls Chrome,
YouTube, Gmail and the like as system apps, so they never show, though a person launches them every day.

## What should happen

The picker lists every app a person can launch: an app not marked system, and a system app with a
launcher entry. System packages with no launcher entry (services, providers) stay out.

## How to see it

The Xiaomi phone (`CLAUDE.local.md`): Settings, Routing, Split tunnelling, Choose apps, search «chrome».

## Evidence

`dumpsys package com.android.chrome`: `flags=[ SYSTEM HAS_CODE ... UPDATED_SYSTEM_APP ... ]`. The phone has
339 system packages and 46 launcher activities.

## Notes

The filter lives in the pinned plugin, so the fix is a plugin release and a pin bump. B-0444 (no app
icons on Windows) reads `appIcons` from the same plugin and goes in the same release.

The person, 2026-11-14: the picker has a «Hide system apps» checkbox by its search, on by default (the
launchable list above) and off showing every package; and the app itself is never in the list, on the phone or
on Windows.

The person, 2026-11-14: the «Hide system apps» checkbox with its label stands under the search field, not on one
line with it.

## Done

Plugin v0.2.19 lists every enabled launchable app under `launchableOnly`, the app itself left out; 36864f22..c98ecdc0 add «Hide system apps» under the search; B-0447 leaves out the other build. Chrome, YouTube and Gmail walked at d2ca2b6a, the exclusion on the M9 walk at 56f14be9 (phone and Windows, 2026-11-14); the checkbox's new place is walked next.

The person approved «Hide system apps» / «Скрыть системные приложения», 2026-11-14.
