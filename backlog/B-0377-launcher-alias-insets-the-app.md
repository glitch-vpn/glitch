# B-0377: Opened from a disguise's launcher entry, the app is narrower than the screen on MIUI

Domain: platform
Kind: defect
Weight: gets in the way
Found: 2026-11-06, the person's walk of the phone build; seen again on d3c7fce1 the same day
Related: B-0032

## What happens

The app does not fill the screen: the top bar, the cards and the navigation pill are inset about 24 dp
on each side, as if its width were capped, and the status bar's strip is black. Started the ordinary way
it fills the screen.

## What should happen

The app fills the screen whichever launcher entry started it.

## How to see it

d3c7fce1 (Xiaomi, MIUI V140), `app.glitch.vpn.debug`, the «Camera» identity enabled:

1. `adb shell am force-stop app.glitch.vpn.debug`, then `am start -n
   app.glitch.vpn.debug/app.glitch.vpn.debug.launcher.Camera`: inset.
2. Force-stop, then `am start -n app.glitch.vpn.debug/app.glitch.vpn.MainActivity`: full width.

## Evidence

- Screenshots on 2026-11-06 of both starts, and of the release build `app.glitch.vpn` (installed
  2026-11-05, before the aliases) started by its launcher entry: full width.
- `dumpsys activity` for the debug task: `mBounds=Rect(0, 0 - 1080, 2400)`, `letterBoxed=false`,
  `areBoundsLetterboxed=false`. The window is the whole screen, so the inset is drawn inside it; it was
  not measured which layer insets.
- `AndroidManifest.xml` declares the three `activity-alias` entries from `8ba746ce` over
  `.MainActivity`; the release build has none.
- Only the «Camera» alias was run. The shell may not switch components (`SecurityException: Shell cannot
  change component state`), so «Glitch» and «Weather» were not tried.

## Notes

Suspected, not shown: MIUI treats an alias's component as an app of its own for its display and
compatibility settings and gives it its own window frame. Things to try, one at a time: the alias's
`android:theme`, `android:resizeableActivity`, `android:maxAspectRatio`, and the same on the other
vendors' ROMs. B-0032's walk checked that each identity launches and persists, not how it looks.
