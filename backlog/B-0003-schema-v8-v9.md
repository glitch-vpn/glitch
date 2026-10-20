# B-0003: Land schema v8 and v9, with every step naming itself and every added column guarded

Domain: data
Kind: debt
Weight: gets in the way
Found: 2026-10-20, the uncommitted work's analysis (W2)
Related: B-0002, B-0004, B-0005, B-0026

## What happens

The uncommitted work raises the schema from 7 to 9: v8 adds `app_settings.desktop_advanced`
(`BOOL NOT NULL DEFAULT 0`), v9 adds `providers.last_used_at` (`DATETIME NULL`). It wraps every step —
`onCreate`, v2 to v7, the `beforeOpen` pragma — in a step that turns a `SqliteException` into
`DatabaseStepFailed(step, extendedResultCode)`, which carries no SQL and no key, and guards v9's
column with a `pragma_table_info` check, so an upgrade a killed run left half done still opens. Tests:
every version 1 to 8 migrated to 9 with `migrateAndValidate`; v7 settings survive; v8 providers survive;
a half-applied upgrade opens; a refused step names itself.

## What should happen

Take from the working tree: `lib/data/db/{app_database,tables,database_key,schema_versions}.dart` and
their `.g.dart`, `drift_schemas/drift_schema_v8.json` and `v9.json`,
`test/data/db/{migration_test,schema/schema,schema/schema_v8,schema/schema_v9}.dart`, and the
`DatabaseStepFailed` case in `lib/data/repositories/store_failure.dart`. v9 stays: B-0004 uses it.

Fix before landing:

- v8 adds a column with no `pragma_table_info` guard, so the failure v9's guard closes is still open
  at `upgrade-to-8`. Guard it.
- The v2–v7 steps are re-wrapped with their SQL unchanged. Say so in the commit body: the SQL of an
  existing migration never changes, and this change keeps that.
- Decide whether the drop in B-0026 joins this bump or becomes v10. Nothing has shipped, so the
  numbering is still free.

## How to see it

`flutter test test/data/db`; regenerate with the three `drift_dev` steps in order and expect no diff.

## Notes

The rules this carries — a step names itself, an added column is guarded — are in `docs/map/data.md`,
*The encrypted database*.

## Done

`7594981`: v8 and v9 through `_addColumnOnce`, each with a half-applied test that fails without its guard. The SQL of the steps to v7 was compared statement by statement and is unchanged. The drop B-0026 asks for is left for v10 or later.

## Cost

From the agents' notifications.

| Role | Model | Effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|---|
| domain-dev | opus | medium | 124k | 74 | 14.2 | 0 |
| domain-reviewer | opus | xhigh | 118k | 36 | 9.0 | 0 (4 non-blocking, fixed) |
| security-reviewer | opus | the type's own | 51k | 15 | 2.4 | 0 |
