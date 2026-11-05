# B-0340: The app draws the denser rows and the quieter colour of the pages

Domain: app-ui
Kind: idea
Weight: gets in the way
Found: 2026-11-05, the coordinator, after the person approved the density and colour rounds on the pages
Related: B-0339, B-0333, B-0287, B-0341

## What happens

The pages moved in several rounds that the app has not followed. Measured against the digest
(`.claude/skills/glitch-design-system/SKILL.md`, resynced at f791ffdf):

- `lib/core/theme` has no `--syntax-*` colours and no home for the per-platform metrics block
  (`--control`, `--control-compact`, `--control-pad[-compact]`, `--icon-btn[-dense|-tonal|-hit]`,
  `--segment`, `--search[-compact]`, `--win-header`, `--rail[-item]`, `--tab-strip`, `--tab`, with the
  desktop overrides); heights are literals in `glitch_button.dart`, `glitch_segmented.dart` and
  `glitch_select.dart`.
- `GlitchToggle` draws a 46-wide striped track; F3 is 36×20, knob 16, inset 2, off a muted-fg ring,
  on an fg track with a bg knob, no hue; F16 is its motion.
- Field rings take green or blue when active; F2 draws them neutral, with a hue only for warning and
  error, and focus as an fg ring plus the 2px accent-blue outline.
- A selected row is green with a ring; on the pages it is a `surface3` fill with no ring, unchanged
  under the pointer, and green is left to controls (segmented, chips, radio, checkbox, swatch, a
  trailing check, the active tab and rail icon).
- BtnLink, the DNS list's edit mode (`ListEditButton`, the dense ×), Radio, the one-line toast (F8),
  the 32 desktop grid of rows, menus and the servers table, and the in-use group told by its chip alone
  (SP2) are all drawn on the pages and not in the app.

## What should happen

The app matches the pages frame by frame: `tokens-sync` first, then the shared widgets in `lib/core/ui`,
then the screens, then one golden pass.

## Notes

The person, 2026-11-05: the density stays as drawn — rows and controls as the pages have them, a
field's message line always reserved (K19's records included), the phone's provider rows flush, the
phone's screen title `display` 20/28, the config editor from 3 lines, no line numbers or highlighting
in the other multi-line fields, and no keyboard-up frame. The config editor itself, folding included, is B-0339.
