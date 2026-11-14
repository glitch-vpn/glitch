# B-0405: Four table heads upper-case their own text

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-11-14, M9's B-0238 check
Related: B-0238
Milestone: B-0401 (M9)

## What happens

The heads of the inspector (`inspector_rows.dart`), the logs (`logs_view.dart`), the diagnostics run
(`diagnostics_run_step.dart`) and the servers table (`servers_table.dart`) each upper-case their own text,
where the section captions go through one widget (`GlitchSectionTitle`, 07584315).

## What should happen

A table head's overline is drawn by one shared piece, as the captions are: one place says how an overline
looks.

## How to see it

`git grep -n "toUpperCase" lib/features` over the four files.

## Notes

Pixels should not move; the goldens of the four tables show whether they did.

## Done

The rebased f8d108e5: `GlitchTableHeadLabel` draws the four heads; the servers table's head was not
upper-cased at all and now reads as the overline the design asks for (six advanced-home goldens redrawn).
