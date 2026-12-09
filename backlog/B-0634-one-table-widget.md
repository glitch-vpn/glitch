# B-0634: One table widget for every table of the app

Domain: app-ui, data
Kind: debt
Weight: gets in the way
Found: 2026-12-02, the person, reviewing the Inspector's resizable columns (B-0632)
Related: B-0632

## What happens

Each table is built on its own: the servers table (`servers_table.dart`, `table_columns.dart` with
`TableColumns` / `ServersTableColumns` / `ServersTableColumnsScope`, widths stored through
`servers_table_column_widths.dart` as `ServersTableColumn { ping, protocol, updated }`) and the Routing
Inspector (`inspector_rows.dart`, `InspectorColumns`, `InspectorTableHead`, `InspectorRow`). B-0632 asks
the Inspector for the servers table's resizing, which on this ground would be built a second time.

## What should happen

The person, 2026-12-02: «Вообще виджет таблиц должен быть единым, что бы можно было future features
добавлять сразу в виджет, тип скрывание колонок я думаю будет фича и пр.» One table widget holds what
every table does — the columns with their ids, default and least widths, which column takes the rest,
the head, the resize edge (K5's `ColumnHandle`, drag and double click to reset), the widths stored per
table, the rows drawn through slots — so a feature added to it (hiding a column later) reaches every
table at once.

## Card
Goal: A shared table widget in `lib/core/ui/` that the servers table and the Routing Inspector both draw
through, with resizable columns and widths stored per table; the servers table moves onto it with no
visible change.
Out of scope: hiding columns (a later idea; the column model leaves room for it, nothing is built for it
now); the Inspector's simple-window layout and its drawer (B-0632, built on this); Logs, which is a list,
not a table.
Domains: app-ui — the widget, its column model and its head and edges; the servers table moved onto it.
data — the stored widths keyed by table (the servers table's existing column `servers_table_column_widths`
keeps its values; the Inspector's set, `app_settings.inspector_column_widths` as K24 names it, joins as a
second key of the same mechanism, one schema step).
Contract: the widget's API (columns, rows, the table's key for stored widths) and the stored-widths
repository by table key, merged before B-0632's build.
Design: K12 (the servers table), K5's `ColumnHandle`, K24 (the Inspector's columns and edges, approved
B-0632). The pages win.
Copy: none.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: the servers table's goldens and tests pass unchanged on the new widget; tests for the widget
(resize, the least width, double click reset, the rest-taking column, widths stored and read back per
table); the schema step with its drift_dev artefacts and migration test; `flutter analyze` clean; areas
`--check` and the named tests outside `test/golden` pass; `dart run tool/merge_task.dart <branch>
--dry-run` passes.
Base: oss after B-0632's design merges

## Done
5ce3a1ffa (rebased), 5add2beed — `lib/core/ui/table_column_layout.dart` (`TableColumn`, `.rest`, `.fixed`,
`TableColumnLayout`), `glitch_table_head.dart` (the head with K5's `ColumnHandle` on each resizable
edge) and `resizable_table.dart` (`ResizableTable`, live drag, write on release, reset on double click);
widths stored per `StoredTable { servers, inspector }` through `SettingsRepository`, schema 42 adding the
Inspector's set. The servers table draws through it with every golden unchanged. Hiding a column, when it
comes, goes into those three files.

## Cost
- domain-dev, Sonnet: 259k tokens, 215 tool calls, 34 min; its own dry run passed; merged by
  `tool/merge_task.dart`.
