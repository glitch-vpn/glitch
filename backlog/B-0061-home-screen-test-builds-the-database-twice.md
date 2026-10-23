# B-0061: Home screen tests build the database class more than once

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-10-20, B-0009
Related: B-0009
Milestone: B-0069 (M3)
Size: S

## What happens

`test/features/home/home_screen_test.dart` prints drift's warning that `AppDatabase` was created
multiple times on most of its tests. They pass.

## What should happen

Each test owns one in-memory database, closed in its tear-down, so drift has nothing to warn about.
Check whether the base before B-0009 already printed it.

## Done

c9c564a: `homeOverrides` always overrides `appDatabaseProvider` with an `inMemoryStore()` closed in `addTearDown`, and the failing-list test in `home_screen_test.dart` does the same.
