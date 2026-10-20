# B-0017: Draw the missing glyphs

Domain: app-ui, design
Kind: debt
Weight: gets in the way
Found: 2026-10-20, the `glitch-design-system` skill, *Icons*; the source settled by the person the same day

## What happens

The UI-kit, Extension New and Cross-platform pages use 24 names the GlitchIcons set has no vector for,
so the pages fall back to Material Symbols and mark them `data-missing`: arrow_forward, block, bolt,
celebration, check_circle, description, drag_indicator, error, extension, flag, lan, palette,
playlist_add_check, playlist_remove, queue_play_next, reviews, shield_lock, smartphone, star,
support_agent, timer_off, warning, wifi_off, workspace_premium. A screen built against those frames has
no glyph to name.

## What should happen

The GlitchIcons vectors are Material Symbols vectors taken from Google's site, so the missing ones come
from the same source, in the same style as the set, into `assets/icons_src/`; then the font is rebuilt
and the roles mapped, as the `icons-sync` skill says. `assets/icons_src/NOTICE` stays accurate: the new
files are Apache-2.0 derivatives. The language setting needs a monochrome glyph too: Figma's `flags`
was a coloured tricolour a monochrome font cannot carry, and the app draws `language` meanwhile.

## How to see it

`ls assets/icons_src/<name>.svg` for each name in the list: none exists. On the pages, each draws as
an element marked `data-missing`.

## Notes

This is the first card to run through the `task` skill once the restructure of the agent setup is
committed. The list is the skill's digest; the pages win where they differ.
