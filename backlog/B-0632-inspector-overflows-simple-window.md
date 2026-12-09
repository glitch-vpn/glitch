# B-0632: The Routing Inspector overflows in the simple desktop window

Domain: design, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-02, the golden pass after B-0626, rendering Info in the 744-wide window
Related: B-0626, B-0618

## What happens

Since B-0626, Info stands in the simple desktop window too (744 wide, 688 beside the rail). With a
connection open in the Routing Inspector, the table keeps its whole column set in about 336 px beside the
details column: Source, Inbound and Outbound run under the details, Flutter reports `RenderFlex overflowed
by 311 pixels on the right` (`lib/features/connection_info/presentation/inspector_rows.dart:89`), and in
the details the labels collide with their values (Port / 443, Network / tcp). The Logs tab fits; the
strip's IPv4 and IPv6 truncate with an ellipsis.

## What should happen

The Inspector reads whole at the simple window's width, with a connection open or not, as it does in the
Table window.

## How to see it

Desktop, Home style Button, Info › Routing Inspector, open a connection. Render:
`scratchpad/golden-pass-B/info_simple_inspector_dark.png` from the golden pass.

## Notes

The person reviewed IS1/IS2 (q73, 2026-12-02): «Нужно дать возможность менять ширину колонок и сделать
что-то с тем что под outbound нехватает места. В остальном ок.» The second round makes the Inspector's
columns resizable as the servers table's are (K5's `ColumnHandle`, stored as
`app_settings.inspector_column_widths`, one set for both windows) and gives Outbound 160 by default.

## Card
Goal: Info's Routing Inspector follows the approved IS1/IS2 and K24 (q73, q74): in the simple desktop
window the table keeps Time, Net, Host, Outbound and Rule, a connection's details open in the F12 drawer
with «Copy JSON» as its footer, the strip runs in two lines with IPv4 and IPv6 whole; in both windows the
columns resize through the shared table widget and their widths are stored.
Out of scope: the Logs tab; hiding columns.
Domains: app-ui — `lib/features/connection_info/presentation/` (`inspector_rows.dart`, `inspector_view.dart`,
`record_details.dart`, the strip): the Inspector moved onto B-0634's `ResizableTable` /
`TableColumnLayout` / `GlitchTableHead` with `StoredTable.inspector`; its own `InspectorColumns` and
head go (one mechanism).
Contract: B-0634 (merged 5add2beed): ids host, source, inbound, outbound, rule; K24's least widths (Host,
Source, Rule 120; Inbound 64; Outbound 80) and Outbound's 160 default; the rest-taking column is Rule on
Mihomo and Host on Xray.
Design: K22, K24, K25 (approved B-0632); frames IS1, IS2 and the Table window's IP3, IP5, IP6, IP8–IP13. The
pages win.
Copy: none new.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: no overflow at 688 with a connection open (a test pumps it); the drawer opens and closes; columns
resize and their widths come back after a relaunch; goldens for IS1 and IS2 and the IP frames the edges
moved, looked at; `flutter analyze` clean; areas `--check` and the named tests outside `test/golden` pass;
`dart run tool/merge_task.dart <branch> --dry-run` passes.
Base: oss at 5add2beed

## Done
80d106eed, 36957d5f6 (with two before them) — the Routing Inspector draws through the shared table
(`ResizableTable`, `StoredTable.inspector`); in the simple window it keeps Time, Net, Host, Outbound and
Rule and opens a connection in the F12 drawer; the strip runs in two lines below 1000 design px; columns
give way in K24's order (`TableColumn.giveWayRank`). Goldens IS1, IS2 and the moved IP frames drawn; twelve
older advanced-inspector images wait for the batch pass. Logs in the simple window are B-0635.

## Cost
- designer, Opus: two rounds, 233k and 275k tokens.
- domain-dev, Sonnet: 293k tokens, 155 tool calls, about 50 min with the give-way round.
