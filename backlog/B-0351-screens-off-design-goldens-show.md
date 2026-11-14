# B-0351: Screens the B-0340 goldens show off the pages

Domain: app-ui, design
Kind: defect
Weight: gets in the way
Found: 2026-11-05, the read of every golden redrawn after B-0340's shared widgets (oss 574d9633)
Related: B-0340, B-0333, B-0341
Milestone: B-0401 (M9)

## What happens

Each spot draws differently from the pages; the shared widgets are right, the screen is not:

- K11's summary buttons (`account`, `help`, `pulse` in `subscription_summary.dart`) are ringed secondary
  icons at 40; K11 draws ghost icon buttons at 32 (28 in the drawer) — `server_selection_servers_*`.
- The supported formats panel (`supported_formats.dart:61`) draws `bg` plus a `border` ring; K6 is `bg`
  only — `add_stepper_as1`.
- The routing-import summary card (`routing_import_panel.dart:442`) is a ring on `surface`; the pages draw
  a `surface2` fill with no ring — `routing_import_*`.
- A touch selection handle hangs under a focused field, desktop included, overlapping the card —
  `routing_import_filled_*` (in the old images too).
- App picker rows draw a bottom border with a one-sided radius and an empty bordered box under the list;
  the package name is body-s, not code-s — `app_picker_panel.dart:183,227`.
- `screen_simple-add-config` is drawn by a stale harness (an 8 gap at the drawer's top, Add not pinned,
  the body cut instead of narrowing to 308); `add_stepper_as1` draws the frame right.
- In `add_stepper_as6`/`am6` the routing-profile address is cut mid-line above Done; the drawer has no
  fade.
- The F19 focus ring in `glitch_settings_group_states` is clipped at the top.
- `screen_mobile-empty` shows «Not connected» over «No servers» and a full-width button, where
  `add_stepper_am0` shows the 300 column.
- Values break mid-word against F2's token wrapping (B-0333): `https://dns.google/dns-` | `query`,
  `ams1.exampl|e.net`, `se|curity` in `share_server_*`; geo URLs and rule values end in an ellipsis in
  `settings_routing_*`.

- On the routing and DNS screens the geo refresh (`geo_settings_section.dart:234`) and the rules view
  toggle (`_ViewModeToggle`, `routing_card_body.dart:647`) are ringed secondary icons: K17 draws a ghost
  refresh, K16 a «Table | Text» segmented; rule rows and geo cards are `surface` on `surface` with a ring
  where K16 draws a `surface2` fill (most of it is the old structure B-0341 replaces).

## What should happen

Each drawn as its frame draws it; the token-wrap helper is B-0333's.

## Notes

A design question beside these: an F19 block inside a sheet or drawer is `surface` on `surface` and has no
visible edge (`am10`, `as8`, `subscription_move_*`) — the pages draw it the same way.

## Done

e8433d46 (supported formats a plain `bg` fill), fa1daeb1 (the routing import summary a `surface2` fill; a
desktop golden pumps on the Windows platform, so no touch handle), e438f80d (app picker rows as K18's app
row), 8c9413a1 (the gallery's duplicate empty-home and add-config scenes removed; the add-stepper goldens
pin those frames), 6a82c79c (a row's divider no longer paints over its focus ring). K11's buttons were B-0385;
the drawer's hard cut above Done is the design's (F12 has no fade); the F19 `surface` on `surface` question
is left open.
