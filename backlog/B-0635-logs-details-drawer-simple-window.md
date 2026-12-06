# B-0635: Info's Logs open a log's details in a column in the simple window

Domain: design, app-ui
Kind: defect
Weight: cosmetic
Found: 2026-12-02, the B-0632 build
Related: B-0632, B-0626

## What happens

In the simple desktop window (744 wide) the Routing Inspector opens a connection's details in the F12
drawer (B-0632), but the Logs tab still opens a log's details in a column beside the list, as the Table
window does. K25's rules give the drawer to logs as well; the B-0632 round drew only the Inspector.

## What should happen

In the simple window a log's details open in the F12 drawer as a connection's do, per K25.

## Card
Goal: in the simple desktop window a log's details open in the F12 drawer, as a connection's do since B-0632: the
same drawer, title (the log's time, up to two lines), fields in its body and «Copy JSON» as its footer; ×, Esc and a
click on the scrim close it, and the row stays selected while it is open. The Table window keeps the column beside
the list.
Out of scope: the Inspector's columns (done in B-0632); the phone's sheet.
Widened in review, 2026-12-06: the tablet opened a record's details in the F6 sheet, though K36 (TB24, TB25, approved
2026-12-01, B-0477) and K25 give it the drawer; the card wrongly said it already followed. The record panel picks its
container through the tree's one choice, `showGlitchPanel(mode:)`, so the tablet opens the drawer too.
Domains: app-ui — `lib/features/connection_info/presentation/` (the Logs tab and `record_details.dart`), reusing the
drawer path B-0632 built for the Inspector: one mechanism, no second drawer.
Design: K25's rules, «Simple-окно» (approved 2026-12-02, B-0632): «лог в simple-окне открывается тем же дровером»;
K23 for the log's fields; IS2 for the drawer's geometry. No new frame: this carries an approved rule to the Logs tab.
Copy: none new.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: at the simple window's width a log opens in the drawer and closes by ×, Esc and the scrim (a test pumps
it); the Table window still opens the column; goldens for the Logs tab with a log open in the simple window, drawn
and looked at; `flutter analyze` clean; areas `--check` and the named tests outside `test/golden` pass;
`dart run tool/merge_task.dart <branch> --dry-run` passes.
Base: oss at ad659a2f4

## Done
`25bb8c386..511bcb7b1` (three commits), merged with the whole suite and the goldens. In the simple window a log's
details open in the F12 drawer, as a connection's do; on the tablet a log's and a connection's open in the drawer too
(K36: TB14, TB24, TB25), which they had not; the phone keeps its sheet and the Table window its column. The record
panel picks its container through `showGlitchPanel(mode:)`, and one getter, `showsRecordDetailsInline`, decides where
details go inline. A golden no longer taps the log level by mistake. Not walked live: goldens and widget tests cover it,
and nothing here touches the connection.

## Cost
fullstack (GPT-6.2 Sol in Cursor), two rounds; domain-reviewer (Claude Opus), review about 113k tokens and 44 calls,
recheck about 135k and 7 calls.
