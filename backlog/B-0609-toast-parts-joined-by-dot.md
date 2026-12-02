# B-0609: Two toasts join their parts with a middle dot

Domain: copy, app-ui
Kind: defect
Weight: cosmetic
Found: 2026-12-01, the designer, drawing B-0608
Related: B-0608

## What happens

The toast after adding configs joins its counts with « · » (`add_config_panel.dart:277`, `parts.join(' · ')`),
and so does the toast of a routing link's result (`server_actions.dart` ~158). The design system allows no
separator glyph in product text (S2 «Разделители»).

## What should happen

Each toast reads as a sentence, or as one line per part, in all six locales.

## How to see it

Add several configs at once where some are refused or not stored, or open a routing link with refused
entries.

## Notes

Once B-0608 lets a toast wrap, the parts can stand as sentences instead of being squeezed onto one line.
The copywriter writes the strings.

## Card
Goal: The toast after an add of configs and the toast of a routing link's result stand their parts one
per line instead of joining them with « · ».
Out of scope: new strings, unless a part does not read on a line of its own in some locale — then the
copywriter writes it and the English and Russian go to the person.
Domains: app-ui — `_outcomeMessage` in `add_config_panel.dart` (~277) and the routing-link result
toast in `server_actions.dart` (~168), whose comment about the toast cutting its tail is no longer true
since the toast wraps (B-0608).
Contract: none.
Design: the wrapping toast of B-0608 (up to six lines on the desktop and the TV); S2 «Разделители»
allows no separator glyph.
Copy: none expected; check the six locales' parts read as lines.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: no « · » joins product text in those two places; tests show both toasts' messages one part
per line; `flutter analyze` clean, areas `--check` and the area tests pass; any golden that moved is
redrawn and looked at.
Base: oss at 0082d7ae1

## Done
bd037bf8b — both toasts join their parts with a line break; every part reads as a line of its own in
the six locales, so no string changed.

## Cost
- fullstack, Sonnet, the type's effort: 95k tokens, 30 tool calls, 11 min. The coordinator read the
  diff whole (about 10 lines of code); no blocking findings. Whole suite at the merge: 7495 passed.
