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
