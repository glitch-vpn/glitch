# B-0018: The theme still carries Figma's light overlay, its container shadows and the yellow selection

Domain: app-ui
Kind: debt
Weight: gets in the way
Found: 2026-10-19, the design review's container decisions; checked in code 2026-10-20
Related: B-0010, B-0019

## What happens

The pages settled things the Dart theme does not follow yet:

- **The light overlay dims**, as the dark one does (`rgba(8,8,8,.35)`); `glitch_colors.dart` still has
  Figma's white veil, `0x59FFFFFF` in Light Neutral and the same in Rose and Cyan.
- **No shadows but the navigation pill's and the toast's**; `glitch_effects.dart` still draws container
  shadows.
- **Selected is green** — `accent-bg-green` with an `accent-green` ring — in both products;
  `server_row.dart` still selects with `accentBgYellow`.
- **Four theme swatches** (`main-dark/light/rorse/cyan-theme`), invariant across themes, for the theme
  picker; `glitch_colors.dart` has two, `themeSwatchDark` and `themeSwatchLight`.
- **The toast's shadow** is `0 8px 20px` in `overlay-inv` (20 Oct 2026).
- **The calm danger button's ring is `accent-pink`** (F1); `GlitchEffects.buttonDanger`
  (`glitch_effects.dart:73-74`) draws it in `brandPink`.
- **The geometry scale** (UI-kit S2): radius 4/8/12/16/24/pill, where `glitch_metrics.dart` has
  8/12/16/24/32; spacing has a 48 the code lacks; S2 has no icon size 8, which the code keeps.

## What should happen

The first `tokens-sync` from the pages carries the overlay and the effects; the selection follows in
the widgets that draw one. Goldens move in all three; look at each in a light theme.
