# B-0010: Land the token changes that survive the redesign, and drop the ones it reversed

Domain: app-ui
Kind: debt
Weight: gets in the way
Found: 2026-10-20, the uncommitted work's analysis (W7)
Related: B-0018, B-0019

## What happens

The uncommitted work changes the theme files: `connectLabel` (JetBrains Mono 500 24, −2 %) with
`JetBrainsMono-Medium.ttf` (OFL, `OFL.txt` already present), `header5Strong` and `headerXsStrong`,
`GlitchColors.themeSwatchDark` / `themeSwatchLight`, `buttonSecondary` and `buttonDangerHovered`
bound to `strongMuted` / `danger` instead of invariant literals, an app-wide `tooltipTheme`, new icon
roles — and a redefined spacing ladder, `spacingXs` 10 and a new `spacingXxs` 8.

## What should happen

Land `connectLabel` and the Medium font (the mascot label on the pages is exactly that style), the
theme swatches, the effect bindings and `tooltipTheme` with its `constraints: BoxConstraints()`.
Drop `spacingXs = 10` and `spacingXxs`: the pages' scale has `--spacing-xs` 8 and no 10, and landing it
would move every committed caller of `spacingXs` by 2 px. Drop the unused `importFile` / `exportFile`
roles. `header5Strong` and `headerXsStrong` wait for B-0019, which replaces the header ramp.

## How to see it

`flutter test test/core/theme`, then the goldens.

## Done

`1caaca1`, `05db0ff`: `connectLabel` in JetBrains Mono Medium on the visor, the four theme swatches drawn by the theme controls, the effect bindings taken from F1, and the tooltip theme. `spacingXs = 10`, `spacingXxs`, the header ramp and the unused roles stayed out.

## Cost

From the agents' notifications.

| Role | Model | Effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|---|
| fullstack | opus | medium | 173k | 85 | 13.6 | 0 (read by the coordinator) |
