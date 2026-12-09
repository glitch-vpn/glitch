# B-0548: The app's tile on Android TV Home looks pixelated

Domain: platform
Kind: defect
Weight: gets in the way
Found: 2026-11-24, the person, on the Mi TV Stick (Android TV Home, `com.google.android.tvlauncher`)
Related: B-0522 (each alias's banner drawn from its icon, made by e2ab5bb9), B-0469

## What happens

Android TV Home's Apps row draws the Glitch tile at about 176x99 px unfocused on the stick's 1280x720
screen (213 dpi). The banner is one 320x180 PNG in `drawable-nodpi` (`tv_banner_glitch`, and the same
for the weather and camera aliases), rendered by `tool/android/tv_banners.py` from
`design/assets/images/mimic/*.svg`. The launcher shrinks it to about 55% with a cheap filter, and the
icon's 2–3 px pink and cyan offsets break into jagged steps. The PNG itself is clean.

## What should happen

The tile is sharp at whatever size the launcher draws it, focused or not, on any TV density.

## How to see it

On the stick, Home › Apps: the Glitch tile beside YouTube or TV Bro.

## Card
Goal: The app's tile on Android TV Home is sharp at the size the launcher draws it, for all three
launcher aliases.
Out of scope: the phone's launcher icons and the adaptive icon's foreground PNG; the mimic SVGs
themselves; any change to which aliases exist.
Domains: platform: the banner drawables under `android/app/src/main/res`, the script that makes them,
and `docs/map/platform.md`'s line about it.
Contract: none. One mechanism: the banner is made from the same mimic SVG as the icon, with the same
background colour (`res/values/launcher_disguise.xml`). Only the format changes, from a raster at a
fixed size to one Android draws at the tile's size.
Design: none new. The banner is today's: the pictogram centred on the flat background, the SVG's 32
canvas at the banner's height, no text, and the tile's rounded first path left out.
Copy: none
Flows: the stick's Home › Apps row, before and after.
Done when:
- each `android:banner` names a drawable Android renders at draw time, a VectorDrawable or a layer list
  of a colour and a vector, made by the script from the SVG. If tvlauncher on API 29 draws a vector
  banner wrong, density buckets from the script instead (xhdpi 320x180 up to xxxhdpi), and say why;
- the old PNGs are deleted;
- `python -I tool/android/tv_banners.py` regenerates exactly what is committed;
- `flutter build apk --debug` builds;
- the tile is sharp on the stick, and the same with focus on it;
- `flutter analyze` and `dart run tool/areas.dart --check` are clean.
Base: oss at 3fb14cef

## Done

65ca9b84. Each launcher alias's `android:banner` is a layer list of its icon's background colour and
a `_pictogram` VectorDrawable written by `tool/android/tv_banners.py` from the same mimic SVG. The SVG's
two drop shadows are offset copies painted beneath the pictogram, and the script refuses any SVG
element or filter step it cannot express. The three PNGs are deleted.
- **On the stick:** Android TV Home on API 29 draws the vector banner. The tile's pink and cyan edges
  are continuous where the raster had steps, and the layout is unchanged, unfocused and focused. Only
  the Glitch alias was seen; the weather and camera aliases are disabled there.
- **Checks:** a second run of the script writes identical files, the debug APK builds with 301 asset
  entries, and analyze and `--check` are clean.
- Not run: a clean-checkout regeneration, other TV densities.
- Cost: fullstack (Sonnet), about 102k tokens, 27 tool calls, 8 minutes. No separate review: platform
  resources and a script, read whole by the coordinator.
