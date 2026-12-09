# B-0339: The add-config field is an editor: it grows, then scrolls, with line numbers and highlighting

Domain: app-ui
Kind: idea
Weight: gets in the way
Found: 2026-11-04, the person on AM2 of the density review
Related: B-0333
Milestone: B-0401 (M9)

## What happens

The add-config field (K7) caps a long paste at 5 lines with «Show all N lines». A field that collapses
and expands jumps under the cursor while it is edited, and the cap hides most of a config that still has
room in the sheet.

## What should happen

As K7, AS2, AP2 and AM2 draw it on the pages:

- the field grows with its content until the sheet, drawer or dialog is at its maximum height, then
  scrolls inside, vertically only; it never collapses, and with the keyboard up it scrolls sooner;
- with more than one line, a gutter of line numbers (code-s, muted-fg, right-aligned, as wide as the
  largest number); a line wrapped by width gets no new number;
- syntax highlighting of WireGuard / AmneziaWG INI, mihomo YAML and xray JSON through the `--syntax-*`
  tokens (dark: the accents; light: darker shades of the same hues, each above 5:1); a link or unknown
  text is plain;
- no highlighting above 2000 lines or 64 KB, with no message.
- JSON objects and arrays, and YAML keys with a nested block and list items with indented fields,
  fold from a chevron beside the line number; a folded line ends in a muted `…` (JSON keeps its closing
  bracket), and the numbers skip the hidden lines. Folding exists only where highlighting does.

## Notes

The `--syntax-*` tokens need `tokens-sync` first. A ready-made editor package is checked for its licence
before it goes in (CLAUDE.md, *Hard rules*); highlighting through a `TextEditingController.buildTextSpan`
override needs no package, and the gutter has to follow the wrapped layout of each line.

## Done

2d21bcfd (the sheet's bottom fade kept in step with its scroll), 9cd33d3c (`GlitchField.configEditor` and
`GlitchConfigPreview` in `lib/core/ui/`), 99b1a5fd (the add stepper's field). Folding is B-0403. A
whole-field edit at 64 KB costs about 140 ms in a debug test on the desktop (highlighting alone about
2 ms); not measured in release or on the phone.
