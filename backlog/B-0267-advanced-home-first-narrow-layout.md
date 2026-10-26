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
