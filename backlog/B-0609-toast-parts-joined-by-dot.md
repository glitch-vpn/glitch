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
