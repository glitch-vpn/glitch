# B-0033: What a free resize of the desktop window does is undecided

Domain: app-ui, design
Kind: decision
Weight: gets in the way
Found: 2026-08-31, the window model; narrowed 2026-09-03
Related: B-0009
Milestone: B-0071 (M5)
Size: S

## What happens

Nothing reads the window's width, so the simple shell survives any size: its body is one centred
column, and a wider window leaves more ground round it. The advanced shell is the problem: its main
screen is a servers table whose columns the design draws at fixed widths inside one 1180 frame. Above
1180 the table must stretch its columns, keep them and leave the rest empty, or stop at 1180 and centre
— the design draws one width, so all three are inventions. Below its frame the window cannot go today;
going below would mean drawing the phone's layout on a desktop, a fourth combination to draw and test.

## What should happen

The person answers, on the advanced shell's servers table, what happens above 1180 and whether the
window may go below its frame. Nothing is wired to width until then.

## Scope, 2026-10-20

The answer decides the advanced servers table's columns, B-0119.

## Decided, 2026-10-26

The person: above 1180 the advanced servers table stretches; the window never goes below its shell's
frame (q33a, q33b). The minimum already holds (`lib/app/desktop_window.dart`). The server column takes
the extra width — it holds the names the narrow frame truncates — and ping, protocol and updated keep
the design's widths.

## Done

The advanced home's table is `Expanded` beside a details column of fixed width
(`AdvancedHome.detailsWidth`); the server column takes the extra width, the others keep theirs. A
golden at the frame plus 300 and a test that the head and the lines move together. Not walked live.
