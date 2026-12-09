# B-0056: Some icon vectors fill by the even-odd rule

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-10-20, B-0017's font rebuild
Related: B-0055
Milestone: B-0069 (M3)
Size: S, with B-0055

## What happens

`dart run icon_font_generator:generator` warns "Some of the outlines are using even-odd fill rule"
when it builds the font from `assets/icons_src/`. Building from the 23 vectors B-0017 added alone gives
no warning. Two of the older vectors, exported from Figma, carry `fill-rule="evenodd"`:
`notifications_unread.svg` and `telegram.svg`.

## What should happen

Every vector fills by the non-zero rule the font format expects, so a glyph with a hole cannot render
filled in on a platform that reads the outline differently.

## How to see it

`grep -l -i evenodd assets/icons_src/*.svg`, or run the generator command in the `icons-sync` skill and
read its output.

## Done

4868107: `notifications_unread.svg` and `telegram.svg` fill by the non-zero rule, and the rebuilt `GlitchIcons.otf` builds without warnings.
