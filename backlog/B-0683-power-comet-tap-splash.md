# B-0683: A tap on the Power Comet connect button draws a Material splash

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-12-07, the person, on a Pixel 9 (Android 17), debug build of oss `dad812b9e`
Related: B-0620, B-0618

## What happens
Pressing the connect button in its «Power Comet» look draws a Material ink splash (a ripple spreading from the touch
point), an effect the design's interactive states do not have: a pressed control changes its own fill or look, it
does not ripple.

## What should happen
The press shows only the look's own pressed state, on every look and every surface built on `InkWell`.

## How to see it
Home with the connect button, look «Power Comet», tap and hold the button on a phone.

## Evidence
`ConnectButton` builds an `InkWell` (`lib/core/ui/connect_button.dart:123`) with `overlayColor` transparent but no
`splashFactory`; the app's theme sets no `splashFactory` either, and only `glitch_options_menu.dart:350` passes
`NoSplash.splashFactory`. Material 3 on Android 12+ draws `InkSparkle`.

## Notes
Check whether the splash comes from that `InkWell` or from the look's own painter before choosing the fix: `NoSplash`
in the theme would cover every `InkWell` at once (`GlitchSurface`, `GlitchButton`, `PlayButton`, `GlitchTapTarget`,
the fields), which matches the design if none of them is meant to ripple.
