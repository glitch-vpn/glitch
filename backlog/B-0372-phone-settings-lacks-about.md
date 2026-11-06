# B-0372: The phone's Settings has no About section

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-06, the person's walk of the phone build; `lib/features/settings/presentation/phone_settings.dart`
Related: B-0058, B-0074

## What happens

On the phone the app's version and the core's and the engines' versions are nowhere. `AboutTab` is
drawn by `desktop_settings.dart` only.

## What should happen

The settings home ends with an ABOUT section: the versions, each copyable, as the desktop's About tab
draws them; the pages put it at the end of the settings home (NM2).

## How to see it

Phone, Settings, scroll to the end: INTERFACE, CONNECTION and Routing, nothing after.

## Evidence

- `phone_settings.dart` has no `AboutTab` or `AboutVersions`; `AboutVersions` and `SupportRow` are in
  `about_tab.dart`, and `coreVersionsProvider` and `appVersionProvider` already feed the desktop's.
- B-0058 is in Done for the About page; its card named NS7 and NP7, the desktop's, and not NM2.
- The Support row waits for a diagnostics wizard: `onCollectDiagnostics` has no caller in `lib/` (M8,
  B-0145).

## Notes

The versions come first; the Support row joins when B-0145 lands, as on the desktop. The phone's About
may also carry what the desktop's has not: the licences (B-0158) and the update check (B-0149).
