# B-0267: The advanced home lays out once at a narrow width when the Windows app starts

Domain: app-ui, platform
Kind: defect
Weight: cosmetic
Found: 2026-10-26, the B-0265 Marionette walk on Windows (150 % display scale, interface scale 100 %)
Related: B-0266, B-0033
Milestone: B-0071 (M5)

## What happens

At startup the servers table head (`servers_table.dart` ~:302) reports 14 RenderFlex overflows of 36 to
44 px, its row laid out 288 px wide. Once the window settles at 1180×730 the table is 648 wide and
nothing overflows. The first frames are laid out in a window that is not yet the advanced frame
(`showDesktopWindow`, `resizeToShell`), and the log fills with overflow reports a QA run reads as
defects.

## What should happen

The first frame the advanced home draws is in its frame's width, or the table holds a width below its
minimum without overflowing (clipped, not painted past); no overflow is reported at startup. Check
the order of `showDesktopWindow` and the shell's first build at 150 %.

## Done

The cause was not found: the startup run on Windows at 150 % showed no overflow. The servers table is
now clipped at its edge when its frame is narrower than its columns (`AdvancedHome`), so a narrow
first layout reports nothing; a widget test holds a 380-wide window.

## Reopened, 2026-11-18

The person's elevated run of the debug build at 93ef26c6 logged, at startup, «A RenderFlex overflowed by
126 pixels on the right» in the advanced footer's heading row (`subscriptions_footer.dart:87`, laid out
104 wide) and another of 19 px. The cause is in the order of things: the window opens at the simple frame
(744 wide, `main.dart` → `showDesktopWindow(ShellMode.desktopBeforeSettings)`); when the stored shell
arrives, `shellModeProvider` turns advanced at once and the whole tree draws the advanced home, while
`windowSizer` only then asks `window_manager` to grow the window. Until the resize lands, the advanced
home is laid out in 744: the table takes its minimum and the details column what is left, 136. Switching
from simple to advanced in Settings takes the same path. The clip B-0267 added hides the table's share and
not the column's.

## Card

Goal: the window never draws a shell larger than itself. On start and on every switch between the
desktop shells, no frame of a shell is laid out in a window smaller than that shell's frame.
Out of scope: a layout below a frame's size for any other reason (the window's minimum is the frame);
the television and the phone, whose window is not ours to size.
Domains: app-ui (`lib/app`: the shell mode the tree draws, `glitch_app.dart`'s `ShellModeScope`,
`window_sizer.dart`), platform (`desktop_window.dart`).
Contract: none.
Design: none.
Copy: none.
Flows: the areas `dart run tool/areas.dart --files <changed files>` names.
Done when: a test drives a switch to advanced with a resize that lands later and finds no build of the
advanced shell before it lands, and one the other way (advanced to simple: the smaller shell may be drawn
at once); `flutter analyze` clean; the areas' tests green.
Base: oss at the commit that files this.

## Done, 2026-11-18 (again)

The tree draws `drawnShellModeProvider` (`lib/app/window_sizer.dart`): growing, the larger shell waits
for the window's resize to land; shrinking, the smaller one is drawn at once (216b95b4, with four tests in
`test/app/window_sizer_test.dart`). The person's elevated run in the advanced shell: the startup overflow
lines are gone from the console. Cost: shared with B-0486's shell fix, one fullstack (Sonnet) 110k tokens,
46 calls, 9 minutes.
