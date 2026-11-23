# B-0277: A failing servers table test leaves a timer that hangs the next one

Domain: app-ui
Kind: debt
Weight: gets in the way
Found: 2026-10-27, B-0201 (seen once)
Milestone: B-0071 (M5)

## What happens

When a test in `test/features/home/servers_table_test.dart` fails, it leaves a pending timer, and the
next test («keeps the head and a line on one set of column edges…») hangs the whole file for minutes.
Alone it passes.

## What should happen

Every test in the file disposes what it starts (pumps out its timers or tears down its widget tree in
`addTearDown`), so one failure is reported as one failure.

## Not reproduced

2026-10-27 on oss 54c0691b: a forced `expect(1, 2)` at the start, the end and in the middle of each test
(an open dialog, an Undo toast, a details tap), a pending one-hour timer and an interface scale that
pushes the menu off the frame each report one failure and the file finishes in seconds. The hang seen in
B-0201 likely came from that branch's own code mid-change (a real timer or a layout exception), not
from the test file. If it returns: keep the first failure's message and a thread dump of the hung run.
The head-and-line test builds two `AppDatabase`s, so drift warns about it on every run.

2026-11-23: not reproduced. Another agent's branch (`b-0277-servers-table-test-hang`, a teardown that pumps
a failed test's tree and a `closeStreamsSynchronously` option on `AppDatabase`) was reviewed and not
merged: with `expect(1, 2)` after the details tap in «opens the details of a subscription from its menu»,
one failure is reported, the file takes 13 s and the next test passes, with or without the branch.
