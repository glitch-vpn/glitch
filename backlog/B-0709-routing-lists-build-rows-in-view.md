# B-0709: Routing's long lists build the rows in view

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-11, B-0169's sweep of lists
Related: B-0169, B-0703, B-0406, B-0706

## What happens

- K16's rules (`lib/features/settings/presentation/routing_rules_section.dart:494`, `_RuleRows`): a `Column` of every
  rule of a group; a profile holds thousands (`routing_import_panel.dart:283` says so). Each app rule watches its label
  (`:508`), so a label that arrives rebuilds them all. The page is a `SingleChildScrollView` on every shell
  (`phone_settings.dart:106`, `advanced_routing.dart:144`, `tablet_settings.dart:122`).
- The rules as text (K16, `:816`): `parseRulesText` of the whole text on every keystroke (`:901`) and `rulesToText` of
  every rule on every parent rebuild (`:862`).
- The app picker of an `app` rule (`app_picker_panel.dart:91`): a `Column` of every installed app (200–600) in a box
  of 5.5 rows, each decoding its icon; the `process` kind beside it is already lazy (`:180`).
- What applies (`what_applies_panel.dart:343`): every planned rule of every group in a panel body.
- Standard routing (K16; NS2, NM3, `standard_routing_body.dart:91`, `:108`): each entry row scans every rule of every
  enabled provider (`standard_routing.dart:140`, `overriddenProvider`), O(entries × provider rules) per build.

## What should happen

These build the rows in view; per-row lookups read a map built once per change.

## Card

Goal: a routing group of thousands of rules opens and scrolls without a pause, and its text mode types without lag.
Out of scope: the rule groups' queries (B-0706); the server lists (B-0703).
Domains:
- app-ui — in two runs. 1. The app picker as `ListView.separated` in its fixed box; What applies through
  `GlitchPanelContent.slivers`; Standard routing's overrides from a map built once. 2. The routing page as a
  `CustomScrollView` whose rules are a `SliverList`, on every shell; the text mode parsing on a debounce and
  converting only when the rules changed. Trap: the rows are `GlitchFocusGroup`s under `GlitchRevealKeyboardFocus`,
  and the desktop's selection assumes every row exists — Tab and Shift+Tab must reach every rule, as B-0406 and
  B-0703's K12 require; do the two together if B-0703's run 2 has merged, reusing its answer.
Contract: none; the mechanism is `GlitchPanelContent.slivers` and the slivers the settings already use for licences.
Design: no change to what is drawn. A golden that moves is a defect of the change.
Copy: none.
Flows: the routing sections `dart run tool/areas.dart --files` names.
Done when: per run, a widget test with a made-up group of 5 000 rules (or 600 apps) shows the rows built stay under a
viewport's bound, the last row is reachable by scroll and by Tab; the routing tests pass; goldens unchanged in CI.
Base: oss at the time of launch
