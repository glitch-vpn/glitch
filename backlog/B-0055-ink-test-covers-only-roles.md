# B-0055: The ink test measures only the glyphs a role names

Domain: app-ui
Kind: debt
Weight: gets in the way
Found: 2026-10-20, B-0017; `test/core/ui/icon_ink_test.dart`
Related: B-0017, B-0056
Milestone: B-0069 (M3)
Size: S, with B-0056

## What happens

`icon_ink_test.dart` rasterises the glyphs `AppIcons` maps to a role. A glyph in the font that no role
names yet is never measured, so a badly cropped vector passes until the screen that uses it lands. The
23 glyphs B-0017 added have no role.

## What should happen

The test measures every glyph the generated `GlitchIcons` class holds, so a new vector is checked on
the commit that adds it.

## Notes

The generated class has no list of its glyphs. The test can read the names from
`assets/icons_src/*.svg` and the codepoints from the class, or the generator's output can be parsed.

## Done

dabc189: `icon_ink_test.dart` reads every codepoint from `GlitchIcons`, checks the count against `assets/icons_src/*.svg`, and measures each glyph's em-box fill.
