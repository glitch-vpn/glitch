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
Goal: The design says how Info's Routing Inspector lays out in the simple window, and the code follows:
the table and a connection's details fit 688 wide with no overflow.
Out of scope: the Table window's Inspector, which fits; the Logs tab.
Domains: design first — the Inspector at the simple window's width: which columns the table keeps, and
whether a connection's details stand beside it or open over it (as the desktop's drawers do); then
app-ui on the same card's next run.
Contract: none.
Design: the Inspector's frames (K-cards of Info, the advanced window's), K42's simple window; the pages
win.
Copy: none expected.
Flows: Info on the desktop.
Done when: frames for the Inspector in the simple window, with and without a connection open, exist and
are approved by the coordinator as a carried decision if they follow an approved pattern, or asked
otherwise; then the build with goldens of those frames and no overflow.
Base: oss after the golden pass
