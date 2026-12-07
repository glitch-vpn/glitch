# B-0604: A large system font overflows the log row and the connection card

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-12-01, the fix round of B-0478 (the tablet), at text ×1.3 and ×1.6
Related: B-0478, B-0167

## What happens

- The two-line log row (`lib/features/connection_info/presentation/logs_view.dart:560`) overflows by 10 on
  the bottom at text ×1.3. The phone draws the same row.
- The K22 connection card's row (`connection_summary_card.dart:75`) overflows by 3 on the right in the
  tablet's 240 lead at text ×1.6 in Russian.

## What should happen

Both hold at the system's large font sizes, as B-0167 asks of every screen: the row grows or the text
wraps or ellipsises as the design says.

## How to see it

`flutter test test/features/connection_info/tablet_info_test.dart` with the text scale set to 1.3; the
TB25 golden pumped at 1.6 in Russian.

## Evidence
2026-12-07, the person on a Pixel 9 (Android 17, `font_scale` 1.15, one step above the default, density 420): every row of
Info › Logs overflows by 4.0 on the bottom, the message line cut under the stripe, in a debug build of oss `603a0c875`.
The phone's row is a fixed 48 (`_PhoneLogRow.height`, `logs_view.dart:531`) handed to the list as its row height, so
any scale above 1.0 overflows; a common setting meets it, not only the large ones, which makes it more than cosmetic.
The desktop row (`LogRow.height`) and the Inspector's rows are built the same way and are to be checked with it.
