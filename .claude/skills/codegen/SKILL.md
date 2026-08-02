---
name: codegen
description: Regenerate all generated code — Drift schema, Riverpod providers, and slang translations
disable-model-invocation: true
---

# Regenerate generated code

This project generates three separate things. Run them together — a partial regeneration
leaves the tree inconsistent and `flutter analyze` output misleading.

## Steps

1. **build_runner** (Drift tables/DAOs + Riverpod providers):
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

2. **slang** (translations):
   ```bash
   dart run slang
   ```

3. **Drift schema snapshot** — only when the schema changed:
   ```bash
   dart run drift_dev schema dump lib/data/db/app_database.dart drift_schemas/
   dart run drift_dev schema steps drift_schemas/ lib/data/db/schema_versions.dart
   ```
   A schema change without a bumped `schemaVersion`, a migration step and a migration test
   is incomplete — stop and say so rather than regenerating past it.

4. **Verify**:
   ```bash
   flutter analyze
   flutter test
   ```

5. **Report** which generated files changed and whether analysis and tests passed. If a
   generator failed, show its actual error — do not summarise it away.

## When to use

- After editing Drift tables, DAOs, or `@riverpod` annotations
- After editing any `lib/i18n/*.json`
- When generated files are missing, stale, or conflict after a merge

## Notes

- Generated files (`*.g.dart`, `*.drift.dart`, `strings.g.dart`) are committed. Never edit
  them by hand.
- Never edit `plugins/glitch_vpn_core/lib/src/bindings_generated.dart` — it belongs to the
  plugin repo and is regenerated there by ffigen.
