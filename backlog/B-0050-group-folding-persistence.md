# B-0050: Whether a folded group in the advanced servers table stays folded after a restart

Domain: app-ui, data
Kind: decision
Weight: cosmetic
Found: 2026-09-04, the person's audit of the built screens (backlog 54)
Milestone: B-0071 (M5)
Size: S

## What happens

The advanced shell's servers table folds a provider's group under its header. A fold lasts as long as
the screen; a restart opens every group again.

## What should happen

The person decides whether a fold survives a restart. If it does, it is a stored preference, with its
migration.

## Scope, 2026-10-20

The answer decides the advanced servers table, B-0119.

## Decision, 2026-10-26

The person: a folded group stays folded after a restart — a stored preference per group, built with the advanced table (B-0119).

## Done

18d6e94-equivalent on oss 56ae74e..ca60070: the advanced home draws K12's servers table (groups by last use, servers by ping, the Automatic chip on groups of two or more, F18 menus shared with the picker, Update) and K5's details column (copy through the F1 icon button's copied state); a fold is stored per group (`providers.folded`, schema v13). Goldens advanced_home_{idle,connected}_{dark,light}. Not walked live. Follow-ups: B-0250, B-0253.
