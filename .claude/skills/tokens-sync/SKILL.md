---
name: tokens-sync
description: Carry the Glitch design tokens from the Claude Design pages in design/ into the Dart theme in lib/core/theme/ — the colour tokens in four themes, the geometry, the type and the effects — and report what changed. Load it when the design's token block changed, and before UI work on frames that use a token the code lacks.
---

# Sync design tokens from the pages

This skill carries the tokens from the token block of the pages in `design/` into `lib/core/theme/`,
the one way they flow (AGENTS.md, *One number lives in one place*). Run it when the design's tokens
changed, not per UI task. Which design is the source: `docs/map/design.md`, *Where the design lives*.

## Where they are

- **Colours**: `design/tokens.css`, the token block every design page loads — `:root` holds the
  theme-invariant ones (`--brand-*`, the `--main-*-theme` swatches, the spacing), and one
  `[data-theme="dark|light-neutral|light-rose|light-cyan"]` rule per theme holds the semantic layer
  (`--bg`, `--surface`, `--accent-green`, `--overlay`…). The block writes `rgb()` and `rgba()`; Dart
  takes `0xAARRGGBB`.
- **Geometry and type**: the UI-kit's S2 section (`design/ui-kit/type.jsx`, `geometry.jsx`,
  `geometry-platforms.jsx`: spacing, radius by element class, control heights, icon sizes, the role type
  scale). The `glitch-design-system` skill digests both; the design wins where they differ.
- **Effects**: the shadow policy in the UI-kit and the cards that state it.
- **Dart**: `glitch_colors.dart` (one `GlitchColors` per theme), `glitch_metrics.dart`,
  `glitch_typography.dart`, `glitch_effects.dart`, exposed through `glitch_tokens.dart` and
  `glitch_theme.dart`.

The pages' variable names are the `GlitchTheme` names in kebab case; the Dart fields are the same
names in camel case (`--accent-bg-green` → `accentBgGreen`), so the two can be diffed by eye.

## Steps

1. Read the token block with Grep, anchored on the selectors above; each rule is one long line, and the
   keyframes below them are longer, so never read the file whole.
2. Compare each theme's values with `glitch_colors.dart`, and the geometry and type with the metrics
   and typography files. List what was added, changed and removed, per theme.
3. Write the Dart. Only the semantic layer and the invariant tokens the pages define go in; nothing
   reads a raw primitive.
4. Verify: `flutter analyze`; `flutter test test/core/theme` — the completeness test must pass in all
   four themes; then the goldens, which show every colour and size that moved (the `goldens` skill).

## Rules

- A new theme on the page is a new theme in the app, not a new column: stop and confirm the scope.
- Never check a sync against dark alone: `brand-*` and `accent-*` coincide there
  (`docs/map/app-ui.md`, *Tokens, never literals*).
- A token removed from the page is a breaking change: find every use before deleting it.
- A change of scale rather than of value — a renamed type role, a spacing step that no longer exists —
  moves callers, not just the token file. It is a task with a card, not a sync.
- Report the added, changed and removed tokens per theme, and the goldens that moved. "Synced" without
  that diff is not a report.
