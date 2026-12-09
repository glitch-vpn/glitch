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
Info › Logs overflows by 4.0 on the bottom, the message line cut under the stripe, in a debug build of oss `063f793e8`.
The phone's row is a fixed 48 (`_PhoneLogRow.height`, `logs_view.dart:531`) handed to the list as its row height, so
any scale above 1.0 overflows; a common setting meets it, not only the large ones, which makes it more than cosmetic.
The desktop row (`LogRow.height`) and the Inspector's rows are built the same way and are to be checked with it.

## Card
Goal: at the system's text scales (×1.15, ×1.3, ×1.6, ×2.0) no row of Info › Logs (phone `_PhoneLogRow`, desktop
`LogRow`), of the Routing Inspector (`InspectorRow`, `TouchInspectorRow`) or of the K22 connection card overflows; a
row keeps its design height at ×1.0 and grows with the text above it, and the K22 row ellipsises or wraps as its frame
says.
Out of scope: other screens (B-0167 is the sweep); the rows' content and layout at ×1.0.
Domains: app-ui.
Contract: one mechanism for a list row's fixed extent under text scaling, in `lib/core/` (beside the other list
helpers), used by every list above: the design height at ×1.0 plus what the row's text lines grow by under the
context's `TextScaler`, so the list keeps a fixed extent and stays lazy over 2000 rows. No per-screen constants for
other scales.
Design: none new — the rows' frames stay; B-0167's rule is that a row grows with the system's text.
Copy: none.
Flows: from `dart run tool/areas.dart --files` on the changed paths.
Done when: widget tests pump each list at ×1.0, ×1.15, ×1.3, ×1.6 and ×2.0 on the phone and the desktop shells and
find no overflow (the overflow collector the settings tests use); the goldens at ×1.0 do not move; `flutter analyze`
clean; areas `--check`.
Base: oss at `f66bd50af`.

## Done
`ec9ef8e8b..39d04cefa` on oss, merged 2026-12-07. A row's fixed extent is its design height at ×1.0 plus what its
text lines grow by, measured as the engine paints them (`textRowExtent`, `lineHeightOf` in `lib/core/ui/`), in whole
logical pixels at every device pixel ratio; the row owns its `RowText`, which the list takes. Info › Logs (phone,
desktop, TV), the Routing Inspector, `GlitchTableHead` (the servers table too) and the K22 card grow with the system's
text and keep their heights at ×1.0, where no golden moved. In K22 a figure or a protocol keeps its width and the
label ellipsises, a name ellipsises (F7), and an address wraps rather than being cut. Tested at device pixel ratios 1,
2.625 and 3 and text ×1.0 to ×2.0, K22 in six locales at the tablet's 240 lead; TB25 at ×1.3 redrawn.
Left: the rest of the app at large text sizes is B-0167's sweep.

## Cost
fullstack (Grok 4.7 in Cursor), three rounds; domain-reviewer (Claude Opus in Claude Code), a review with probes at
real device pixel ratios and a recheck; the coordinator's rebase so each commit compiles.
