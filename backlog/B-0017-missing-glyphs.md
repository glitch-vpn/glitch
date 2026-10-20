# B-0017: Draw the missing glyphs

Domain: app-ui, design
Kind: debt
Weight: gets in the way
Found: 2026-10-20, the `glitch-design-system` skill, *Icons*; the source settled by the person the same day

## What happens

The UI-kit, Extension New and Cross-platform pages use 23 names the GlitchIcons set has no vector for,
so the pages fall back to Material Symbols and mark them `data-missing`: arrow_forward, block, bolt,
celebration, check_circle, description, drag_indicator, extension, flag, lan, palette,
playlist_add_check, playlist_remove, queue_play_next, redeem, reviews, shield_lock, smartphone, star,
support_agent, timer_off, warning, workspace_premium. A screen built against those frames has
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

## Card

Goal: every glyph the design pages draw exists in the GlitchIcons font, so nothing on the pages falls
back to Material Symbols and a screen built against them can name its icon.
Out of scope: `AppIcons` roles — a role is added by the card that builds the screen using it, since no
widget names these glyphs yet. The extension drawing the font (its own B-0006).
Domains: app-ui — 23 vectors into `assets/icons_src/`, the font and `glitch_icons.g.dart` rebuilt,
`assets/icons_src/NOTICE` brought up to date. design — the coordinator copies the rebuilt font and its
names into `design/` after the merge.
Contract: none.
Design: the names are the `glitch-design-system` skill's *Icons* list: arrow_forward, block, bolt,
celebration, check_circle, description, drag_indicator, extension, flag, lan, palette,
playlist_add_check, playlist_remove, queue_play_next, redeem, reviews, shield_lock, smartphone, star,
support_agent, timer_off, warning, workspace_premium. The language setting's glyph: check what the
pages draw for it; if it is a glyph the font already has, that note on this card is closed.
Copy: none.
Flows: none; UC-01 and UC-02 only if a golden moves.
Done when: `ls assets/icons_src/<name>.svg` finds all 23; `flutter analyze` is clean; `flutter test
test/core/ui/icon_ink_test.dart test/core/ui/app_icons_test.dart test/core/theme test/golden` passes
with no golden redrawn; `dart run tool/areas.dart --check` passes.
Base: oss at 62d3fcf

## Done

`5128d9a` — the 23 vectors, Material Symbols Rounded filled, proved against nine glyphs the set already
had; the font and `glitch_icons.g.dart` rebuilt; `NOTICE` counts the 117 files and names the 23.
Verified on the merged commit: `flutter analyze` clean, the whole suite passing (1249), no golden
redrawn, the 23 measured by a throwaway copy of the ink test (B-0055), and `probe_page.py` finding
nothing missing on the three pages once the font and its names were copied into `design/`. The language
setting draws `language`, which the font already had.

## Cost

| Role | Model | Effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|---|
| fullstack | opus | medium | 109,352 | 44 | 7.8 | 0 (read whole by the coordinator) |
