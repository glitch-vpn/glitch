# B-0406: Tab never reaches the servers table's rows past the lazy list's edge

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-14, M9's B-0302 (Tab by groups)
Related: B-0302
Milestone: B-0401 (M9)

## What happens

The advanced home's servers table body is a lazy `ListView` (`lib/features/home/presentation/servers_table.dart`);
a row past about 250 px of the list's cache is not built, so Tab stops at the last built row and never reaches
the rest. The file's own trap note says so.

## What should happen

Tab reaches every row of the table, scrolling it into view, as it reaches every other control.

## How to see it

A provider with enough servers to overflow the table; Tab through the table from its first row.

## Notes

Either the list builds the rows Tab moves to (scrolling ahead of the focus) or the table is not lazy below
a size the store makes real; measure before choosing.

## Done

The rebased 477470d3: forward Tab already reached every row; Shift+Tab from the first stop wrapped to the
last built row. The table body is no longer lazy (as Settings is built): fine to a few hundred rows,
measured in a debug test (1 000 rows: first build 3.1 s against 0.55 s lazy).
