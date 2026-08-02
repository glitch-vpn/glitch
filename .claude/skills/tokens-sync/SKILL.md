---
name: tokens-sync
description: Re-export the Glitch design system from Figma variables into Dart tokens — four theme modes, typography and effects
disable-model-invocation: true
---

# Sync design tokens from Figma

Tokens are exported into Dart **once** and read as `context.tokens.*`. Run this skill when
the design system itself changed in Figma — not per UI task.

File key: `OLD_FIGMA_FILE_KEY`. Load the `figma-use` skill before calling `use_figma`.

## What to pull

Figma has two variable collections. **Only the semantic one is exported.**

- `redesign colors` — raw primitives (`bg-100…500`, `blue-100…500`, …). Never referenced
  from Dart; it exists so the semantic layer has something to alias.
- `GlitchTheme` — 40 semantic tokens across four modes: `DarkTheme`, `Light Neutral`,
  `Light Rose`, `Light Cyan`. This is the export.

## Steps

1. **Collections and modes** — confirm the mode set has not changed:
   ```js
   const cs = await figma.variables.getLocalVariableCollectionsAsync();
   return cs.map(c => ({ name: c.name, modes: c.modes.map(m => m.name), n: c.variableIds.length }));
   ```
   A new mode means a new theme in the app, not just a new column — stop and confirm scope.

2. **Values per mode** — for every variable in `GlitchTheme`, read `valuesByMode`, resolve
   `VARIABLE_ALIAS` to the target, and convert colours to hex (channels are 0–1; include the
   alpha byte when `a < 1`).

3. **Typography** — `figma.getLocalTextStylesAsync()`. Three families are in use: Tektur
   (headers), Fira Sans (body), JetBrains Mono (code and links). Carry the per-size
   letter-spacing on `code-*` across; it is not decorative.

4. **Effects** — `figma.getLocalEffectStylesAsync()`, with full offsets, colours, blur and
   spread. The aberration styles are three zero-blur drop shadows in brand colours; they are
   the product's identity and must be transcribed exactly.

5. **Write** `lib/core/theme/`: token class + one map per mode, typography, effects, exposed
   through a `ThemeExtension`. Keep token names identical to Figma so the two can be diffed
   by eye.

6. **Verify**: `flutter analyze`, then `flutter test` — the token-completeness test must
   still pass for all four modes, and goldens will show any colour that moved.

## Rules

- `brand-*` are theme-invariant; `accent-*` adapt. They coincide in `DarkTheme`, so never
  validate an export against dark alone.
- A token removed in Figma is a breaking change — find its usages before deleting.
- Report added, changed and removed tokens explicitly. "Synced" without a diff is not a
  report.
