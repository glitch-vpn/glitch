# B-0410: Colour-coded text and warning glyphs fall short of contrast in the light themes

Domain: design, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-14, M9's B-0355 (warning text shade), measured
Related: B-0355

## What happens

Measured against the light themes' surfaces (WCAG relative luminance):
- yellow text that is one hue of a colour code — ping 151–500 ms, wg/awg, the log level, Connecting, «4/6»
  checks — stays below 4.5:1, and so does `accent-blue` and `accent-green` text;
- warning rings and lone warning glyphs (the K12 Protocol column's `warning`) are 1.25–1.8:1, under the
  3:1 non-text contrast;
- K4's subscription info is drawn at opacity 0.8, which brings its warning text to about 3.9–4.2:1.

## What should happen

Every text holds 4.5:1 and every meaningful glyph or ring 3:1 in all four themes, the colour codes
included, decided on the pages (a text shade per accent, as `warning-fg` did for warnings) and carried by
`tokens-sync`.

## Notes

A design decision first: a text shade per accent for the light themes, and whether K4's 0.8 opacity stays.
B-0355's `contrast.py` (session scratch) reproduces the ratios; `tokens_test.dart` holds `warning-fg` to
4.5:1 and can hold the others.

The person, 2026-11-14: do it.

The person, 2026-11-15: dark `danger-fg` is #FF5699 (the same hue as `danger`, lighter, 4.5:1 on every dark surface).
