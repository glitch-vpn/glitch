# B-0409: The overline renders differently under the Windows platform theme

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-14, M9's B-0351 (desktop goldens now pump on the Windows platform)
Related: B-0351, B-0405
Milestone: B-0401 (M9)

## What happens

When the desktop goldens moved from the Android to the Windows platform theme, the advanced table head's
overline in `left_out_advanced_{dark,light}` changed, although nothing else of the text did: the overline's
style leaves some property to the platform's text theme.

## What should happen

Every token text style (`lib/core/theme/`, the overline first) names everything it renders with, so a
platform's own text theme changes nothing: the same pixels on Android, Windows and the goldens.

## How to see it

Diff `left_out_advanced_dark.png` before and after fa1daeb1.

## Notes

Find which property (letter spacing, height, font features, the fallback family) comes from the platform.
