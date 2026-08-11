---
name: icons-sync
description: Export new or changed icons from the Figma icons component set into the Dart icon font — one SVG per glyph, then regenerate GlitchIcons
disable-model-invocation: true
---

# Sync icons from Figma

The icon font is generated, not hand-authored: `assets/icons_src/*.svg` → `GlitchIcons.otf` +
`lib/core/theme/glitch_icons.g.dart`. Run this when the design added or changed icons — not per UI
task. No stock icon set is used, and none can be (CLAUDE.md §7).

File key: `OLD_FIGMA_FILE_KEY`. Icons component set: node `381:1585` (one `icon=<name>` symbol
per glyph). Load the `figma-design-to-code` skill before the Figma reads.

## What to pull — only what the app uses

The set carries glyphs this OSS client does not: payments and other VPN apps (`happ`, `hiddify`,
`cart`, `bitcoin`, `credit_card*`, `loyalty`, `payment_method`, …). Do NOT bulk-import the whole
delta. `get_metadata` on `381:1585` lists every `icon=<name>` with its node id; diff that against
`assets/icons_src/*.svg` (the repo uses snake_case filenames) and pull only the glyphs the screens
you are building actually reference.

## Steps

1. **Export each missing glyph as its vector node.** `download_assets(nodeId, defaultFormat: svg)`
   returns an `export` (the whole 24×24 frame — WRONG, it carries the frame's padding) and one
   `svgAssets` entry (the vector layers, artwork-tight — RIGHT; §7: "the SVG canvas equals the
   artwork"). Take the `svgAssets` URL and `curl` it down. The URLs are short-lived — treat as secret.
2. **Clean the SVG to the repo form.** Figma's export carries junk the repo icons never have:
   `fill="#…"`, `id="…"`, `preserveAspectRatio="none"`, `overflow`, `style`. Strip all of them — the
   glyph must inherit `currentColor` (no fill), and `preserveAspectRatio="none"` would distort it.
   Keep exactly `<svg xmlns width height viewBox><path d="…"/></svg>`; match an existing icon
   (e.g. `route.svg`) byte-shape. One pass does it:
   ```
   sed -i -E 's/ (preserveAspectRatio|overflow|style|fill|id)="[^"]*"//g' <name>.svg
   ```
   The viewBox stays **tight** (e.g. `0 0 22.7368 24`) — the generator normalises the icon's
   **longest side** into the em box, so that longest side MUST be 24 or `icon_ink_test` fails. Save
   snake_case to `assets/icons_src/<name>.svg`.
3. **Regenerate the font** (CLAUDE.md §13, verbatim — never hand-edit `glitch_icons.g.dart`):
   ```
   dart run icon_font_generator:generator assets/icons_src/ \
     assets/fonts/glitch_icons/GlitchIcons.otf \
     --output-class-file=lib/core/theme/glitch_icons.g.dart \
     --class-name=GlitchIcons --font-name="Glitch Icons" --format
   ```
   The filename becomes the glyph constant: `dns.svg` → `GlitchIcons.dns`,
   `globe_2_question.svg` → `GlitchIcons.globe2Question`.
4. **Map roles.** A widget names a role, never a glyph: add `AppIcons` entries (role → glyph) in
   `lib/core/ui/app_icons.dart`, reached as `context.tokens.icons.<role>`. A new UI meaning gets a
   new role; never point a role at a lookalike glyph.
5. **Verify.** `flutter analyze`; then `flutter test test/core/ui/icon_ink_test.dart` — it rasterises
   every glyph and fails if any stops filling the em box by the same fraction (a bad vector, or a
   longest side ≠ 24). Then the full suite.

## Rules

- A glyph the app needs that is not in the Figma set is a design gap — STOP and ask; do not fake it
  with a lookalike from the existing font. A new icon means a new vector in Figma first, so the
  design stays the source of truth for what exists.
- The font (`assets/`) is not under the code licence; keep the `NOTICE` in `assets/icons_src/`
  accurate if the provenance of a glyph changes.
- Report the glyphs added, the roles mapped, and the `icon_ink_test` result. "Synced" without that
  diff is not a report.
