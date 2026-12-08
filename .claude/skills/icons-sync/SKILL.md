---
name: icons-sync
description: Bring a new or changed icon vector into assets/icons_src and rebuild the GlitchIcons font and its Dart class from it, then map the role widgets read. Load it when the design added or changed a glyph, and before UI work on frames that use a glyph the font lacks.
---

# Sync icons into the font

The icon font is generated, never hand-authored: `assets/icons_src/*.svg` →
`assets/fonts/glitch_icons/GlitchIcons.otf` and `lib/core/theme/glitch_icons.g.dart`. The vectors in
`assets/icons_src/` are the font's source, and the design pages draw from the same font
(`design/glitch-icons.js`); which design is the source: `docs/map/design.md`, *Where the design
lives*. Run this when the design added or changed a glyph,
not per UI task. No stock icon *font* is used, and none can be (`docs/map/app-ui.md`, *Icons*); the
vectors themselves are Material Symbols.

## What to bring in

Only the glyphs the app uses. The set carries glyphs this client does not need — payments, other VPN
apps (`happ`, `hiddify`, `cart`, `bitcoin`, `credit_card*`, `loyalty`, …); do not bulk-import. Which
names exist is the design's call: the `glitch-design-system` skill, *Icons*, lists the names the pages
use that have no vector yet.

The vectors are Material Symbols, taken from Google's site, and a missing one comes from the same
source in the set's own style: compare it with a neighbouring glyph in `assets/icons_src/` before
adding it. A name Material Symbols does not have is a gap in the design: ask for the vector. Never
stand in a lookalike from the font.

## Steps

1. **The vector, tight to its artwork.** One SVG per glyph, its canvas equal to the artwork rather than
   a padded frame. A symbol downloaded from Google's site comes on a padded square canvas (typically
   `viewBox="0 -960 960 960"`): crop it to the artwork and scale it, as step 2 says. The set's
   Material Symbols are the Rounded style, filled (`materialsymbolsrounded/<name>_fill1_24px.svg` in
   `google/material-design-icons`); compare a download with a glyph the set already has before trusting
   the style. Keep the shape the set's files share, `<svg width height viewBox fill="none" xmlns><path
   d="…" fill="#FEFEF1"/></svg>`, with whole-number `width` and `height` that round the artwork up: no
   `id`, no `style`, no `overflow`, no `preserveAspectRatio="none"` (it would distort the glyph). The
   generator ignores the fill; the glyph takes `currentColor`.
2. **Its longest side is 24.** The generator normalises each glyph's longest side into the em box, so
   the viewBox stays tight (`0 0 22.7368 24`) with 24 on the longest side, or
   `test/core/ui/icon_ink_test.dart` fails. Save it as `assets/icons_src/<snake_case_name>.svg`.
3. **Rebuild the font** — never hand-edit `glitch_icons.g.dart`:
   ```sh
   dart run icon_font_generator:generator assets/icons_src/ \
     assets/fonts/glitch_icons/GlitchIcons.otf \
     --output-class-file=lib/core/theme/glitch_icons.g.dart \
     --class-name=GlitchIcons --font-name="Glitch Icons" --format
   ```
   The filename becomes the constant: `dns.svg` → `GlitchIcons.dns`,
   `globe_2_question.svg` → `GlitchIcons.globe2Question`.
4. **Carry the font to the design pages.** They draw the same font from their own copy: copy the rebuilt
   `GlitchIcons.otf` over `design/assets/fonts/glitch-icons/GlitchIcons.otf`, and set every codepoint in
   `design/glitch-icons.js`'s `GLYPHS` to the one in `lib/core/theme/glitch_icons.g.dart`, adding the new
   name, and add the name to `iconSet` in `design/ui-kit/type.jsx` (the S2 grid) with its count. The generator
   numbers glyphs alphabetically, so a new glyph moves each later one by one, and a map left behind draws
   the wrong icon without a warning. Render a page that uses a glyph after the new one and look.
5. **Map the role.** Add the glyph's `AppIcons` entry in `lib/core/ui/app_icons.dart`; how roles and
   glyphs relate: `docs/map/app-ui.md`, *Icons*.
6. **Verify.** `flutter analyze`; `flutter test test/core/ui/icon_ink_test.dart test/core/ui/app_icons_test.dart`
   — the ink test rasterises every glyph in the font and fails when one stops filling the
   em box by the same fraction; then the goldens.

## Rules

- A glyph the app needs that neither the set nor Material Symbols has is a design gap: stop and ask
  for the vector.
- The vectors carry Material Symbols' Apache-2.0 terms (`assets/icons_src/LICENSE`); keep
  `assets/icons_src/NOTICE` accurate when a glyph is added or its provenance changes.
- Report the glyphs added, the roles mapped and the ink test's result. "Synced" without that is not a
  report.
