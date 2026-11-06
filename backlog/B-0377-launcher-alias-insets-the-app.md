# B-0377: Opened from a disguise's launcher entry, the app is inset 24 dp on every edge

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

- 2026-11-06, `dumpsys activity top`, the app's own view hierarchy: through `Camera` the decor's
  `LinearLayout` is at `66,66-1014,2204` and the Flutter view at `0,0-948,2138` inside it; through
  `MainActivity` they are `0,0-1080,2270`. The window's frames, its configuration and its attributes
  are identical in the two `dumpsys window` blocks, so the system hands both the whole screen.

## Notes

Not MIUI. The decor is padded by the window background's padding: `LaunchTheme`'s `windowBackground`
is `launch_background`, a layer-list holding `splash_logo_inset`, which insets 24 dp on every side
(66 px at 440 dpi), and a layer-list reports its items' insets as its padding. `FlutterActivity`
leaves `LaunchTheme` for the `NormalTheme` named in the activity's own `<meta-data>`
(`io.flutter.embedding.android.NormalTheme`), looked up on the component the activity was started as.
An `activity-alias` carries no such `<meta-data>`, so an activity started through one stays on
`LaunchTheme`.

B-0032's walk checked that each identity launches and persists, not how the screen looks.

## Card
Goal: The app fills the screen whichever launcher entry started it.
Out of scope: The splash artwork, and other vendors' ROMs (the cause is the app's own theme, not MIUI's).
Domains: platform (the three launcher aliases in `AndroidManifest.xml`; the trap in `docs/map/platform.md`).
Contract: none.
Design: none.
Copy: none.
Flows: AF-02/install, then the walk of this card's own cold starts; UC-02 for the person.
Done when: a cold start through each of `MainActivity` and the three aliases on d3c7fce1 shows the top bar's first non-black pixel at 0 px in a 1080-px screenshot, and `dumpsys activity top` shows the Flutter view at `0,0-1080,2270`; `flutter build apk --debug`, `flutter test test/app/launcher_disguise_test.dart`, `dart run tool/areas.dart --check`.
Base: oss at da516bbf.

## Done, 2026-11-06

Commit 58d515ee: each of the three `activity-alias` entries carries `MainActivity`'s `NormalTheme`
`<meta-data>`, and `docs/map/platform.md` names the trap.

Verified on d3c7fce1 (MIUI V140), `app.glitch.vpn.debug`, a cold start each time: `MainActivity`,
`Camera`, `Weather` and `Glitch` all lay the Flutter view out at `0,0-1080,2270` in
`dumpsys activity top`, where it was `0,0-948,2138` through an alias before; the screenshots of `Camera`
and `Weather` fill the width. `Glitch` and `Weather` were reached by switching the identity through the
app's own tiles with Marionette, since the shell may not change a component's state; the identity
«Easy Cam» the device had was put back, with one launcher entry left. `flutter build apk --debug`,
`flutter test test/app/launcher_disguise_test.dart` and `dart run tool/areas.dart --check` pass. The
install was `adb install -r` over the last build, and the app opened with its configs.

Not run: the connect, consent and split-tunnel sections of AF-02, which a theme in the manifest does
not touch; `style-reviewer`, since the diff holds no Dart; the release build, which has no aliases;
another vendor's ROM.

## Cost

Done by the coordinating session itself, no agents: the work was a measurement loop on the phone and a
three-line change, where a launch would have cost more than the fix.
