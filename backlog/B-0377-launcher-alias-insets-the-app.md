# B-0377: Opened from a disguise's launcher entry, the app is narrower than the screen on MIUI

Domain: platform
Kind: defect
Weight: gets in the way
Found: 2026-11-06, the person's walk of the phone build; reproduced on d3c7fce1 the same day
Related: B-0032

## What happens

The app does not fill the screen: the top bar, the cards and the navigation pill are inset 24 dp on
each side, as if its width were capped, and the strip under the status bar is black. Started through
`MainActivity` it fills the screen. Every launcher identity does it.

## What should happen

The app fills the screen whichever launcher entry started it.

## How to see it

d3c7fce1 (Xiaomi, MIUI V140), `app.glitch.vpn.debug`, a cold start each time (`am force-stop`, two
seconds, `am start -n <component>`, a screenshot nine seconds later), the first non-black pixel of the
top bar's row in the 1080-px-wide screenshot:

| Component | First pixel |
|---|---|
| `app.glitch.vpn.debug.launcher.Camera` (twice) | 66 px (24 dp) |
| `app.glitch.vpn.debug.launcher.Glitch` | 66 px |
| `app.glitch.vpn.debug.launcher.Weather` | 66 px |
| `app.glitch.vpn.MainActivity` (twice) | 0 |

The identities were switched through the app's own tiles, driven with Marionette; the identity «Camera»
the device had was put back afterwards.

## Evidence

- Screenshots of each start, and of the release build `app.glitch.vpn` (installed 2026-11-05, before
  the aliases) started from its launcher: full width.
- `dumpsys activity` for the task: `mBounds=Rect(0, 0 - 1080, 2400)`, `letterBoxed=false`. The window is
  the whole screen. Marionette lists the home's connect button 325 wide from x 10 on a 392 dp screen, so
  the app lays out in the narrower width: the inset is not a drawing on top of a full-width layout.
- `AndroidManifest.xml` declares the three `activity-alias` entries from `8ba746ce` over `.MainActivity`;
  the release build has none.

## Notes

Suspected, not shown: MIUI treats an alias's component as an app of its own for its display
compatibility and gives it a narrower frame. Things to try, one at a time: the alias's `android:theme`,
`android:resizeableActivity`, `android:maxAspectRatio`, a `<meta-data>` for the max aspect ratio on the
application. Other vendors' ROMs were not tried. B-0032's walk checked that each identity launches and
persists, not how the screen looks.
