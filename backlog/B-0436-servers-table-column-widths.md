# B-0436: The advanced servers table's columns can be resized

Domain: app-ui, design
Kind: idea
Weight: gets in the way
Found: 2026-11-14, the person's walk of the desktop app (M9, B-0401)
Related: B-0401

## What happens

The advanced shell's servers table has fixed column widths.

## What should happen

The person can drag a column's edge to change its width.

## How to see it

Windows, advanced shell, the home's servers table.

## Evidence

The person's report, 2026-11-14.

## Notes
The person, 2026-11-14: widths are remembered on the device between launches; a double click on a column's edge puts its default width back.

## Done

616a630b..6632270b: Ping, Protocol and Updated resize by their edge in the head, Server gives way, each has a minimum, a double click restores the default, the widths are kept in `app_settings` (schema 35). Walked at 63e117b8 on Windows with posted mouse messages, across a restart.
