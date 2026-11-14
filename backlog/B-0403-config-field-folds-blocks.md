# B-0403: The config field folds JSON and YAML blocks

Domain: app-ui
Kind: idea
Weight: cosmetic
Found: 2026-11-14, split from B-0339 when the field was built without folding
Related: B-0339, B-0399
Milestone: B-0401 (M9)

## What happens

The config field (`GlitchField.configEditor`, `GlitchConfigPreview`, `lib/core/ui/config_editor/`) grows,
scrolls, numbers its lines and highlights INI, YAML and JSON, but folds nothing.

## What should happen

As K7, AS2, AP2 and AM2 draw it: JSON objects and arrays, and YAML keys with a nested block and list items
with indented fields, fold from a chevron beside the line number; a folded line ends in a muted `…` (JSON
keeps its closing bracket), and the numbers skip the hidden lines. Folding exists only where highlighting
does.

## How to see it

Add a configuration and paste a long xray JSON or mihomo YAML.

## Notes

An editable `TextField` cannot hide lines: folding needs a view of its own over the text (the hidden ranges,
the `…`, the chevrons in the gutter) — `docs/map/app-ui.md` says where the field stops today.

## Done

b4cf7bfb, 969a47b3, 142a3cef: fold ranges ported from the replica; a folded value is drawn by a read-only
projection while the field is unfocused, and focus or an edit drops every fold, so nothing typed is ever
hidden or altered; the preview folds the same way.
