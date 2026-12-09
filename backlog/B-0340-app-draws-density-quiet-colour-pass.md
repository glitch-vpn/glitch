# B-0340: The app draws the denser rows and the quieter colour of the pages

Domain: app-ui
Kind: idea
Weight: gets in the way
Found: 2026-11-05, the coordinator, after the person approved the density and colour rounds on the pages
Related: B-0339, B-0333, B-0287, B-0341

## What happens

The pages moved in several rounds that the app has not followed. Measured against the digest
(`.claude/skills/glitch-design-system/SKILL.md`, resynced at 7ecdd30b):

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

## Card
Goal: The app's theme and shared widgets match the pages after the density and colour rounds, so every screen built on them follows.
Out of scope: the routing and DNS screens' structure (B-0341); the config editor (B-0339); screens' own layouts beyond what a shared widget changes.
Domains: app-ui — `lib/core/theme` (tokens-sync: the `--syntax-*` colours, a home for the per-platform metrics block — `--control`, `--control-compact`, `--control-pad[-compact]`, `--icon-btn[-dense|-tonal|-hit]`, `--segment`, `--search[-compact]`, `--win-header`, `--rail[-item]`, `--tab-strip`, `--tab` — with the desktop overrides) and `lib/core/ui` (the toggler F3 36×20 and its F16 motion, neutral field rings F2, the selected row `SELECTED_ROW`, Radio, BtnLink F1, the one-line toast F8, `ListEditButton` and the dense ×, rows and menus on the desktop's 32 grid, heights read from the metrics instead of literals)
Contract: the new theme tokens in `lib/core/theme`, landed first
Design: the UI-kit cards F1–F20 and the K cards they feed; the digest `.claude/skills/glitch-design-system/SKILL.md` (resynced 7ecdd30b and after); the pages win where they disagree
Copy: none
Flows: from `dart run tool/areas.dart --files <changed>`
Done when: `tokens_test` resolves every token in four themes; the areas' tests; the goldens redrawn once by the coordinator after the merge and read in both themes
Base: oss at the commit the launch names

## Shared widgets merged, 2026-11-05

Tokens 37bf0f12; fields 64b469b0, d7710e81; toggler, checkbox, radio 0445b07e; bottom navigation F17
97211669; buttons, segmented, link 122de744; rows, groups, menus, toast, list edit d9b09046.

Left for the integration pass, before the goldens:
- the rows that own a toggle pass it `hovered`, `pressed`, `focused`, `enabled` (`settings_screen.dart`,
  `routing_card_body.dart`);
- `GlitchFieldTone.valid` goes with its caller in `add_config_stepper.dart`;
- F16's curve and the 150 ms reduced fade move into `GlitchMotion` (one owner; the toggle and the bottom
  bar hold copies);
- `BottomBarGeometry`'s design numbers get one owner;
- `DenseRemoveButton` becomes the dense variant of `GlitchButton.icon`;
- the screens' own selection: `servers_table.dart` in-use group ground (SP2: no panel), `choice_rows.dart`'s
  ring (K10 choice: none), the `surfaceStroke` rings in `routing_card_body.dart` and `dns_card_body.dart`;
- the delete-server toast fits one line (copy); `home.deleteServer.title` goes if unused;
- `docs/code-style.md`: the search's hover is its fill (§1.4), where a child control's state comes from,
  a spring beside the named durations, a hand-driven ticker and a painter that redraws glyphs, core/ui
  reading the density (§3.5);
- then the goldens, once.

## Done

oss 37bf0f12 (tokens) through 513c8d25 (the last goldens): the theme's syntax colours and per-platform metrics;
the shared widgets (toggler F3/F16, checkbox, radio, fields, buttons, segmented with its plate, BtnLink, rows,
menus, toast, list edit, the dense dismiss); the F17 bottom bar; the 56 rail, 40 window header; the row-title
face; the screens' own selection and rings; the motion started from its first painted frame. Goldens redrawn
and read twice in both themes. Walked on the phone (bar, toggler, toast with Undo, selection, focus) and on
Windows unelevated (advanced shell geometry); the simple desktop shell cannot be reached (B-0020). Screens
still off the pages are B-0351; the settings tab strip is B-0122.
