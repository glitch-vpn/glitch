---
name: codegen
description: Regenerate all generated code together — Drift and Riverpod through build_runner, slang translations, and the Drift schema artefacts after a schema change. Load it after editing a Drift table or DAO, an @riverpod annotation or any lib/i18n JSON, after a merge, and whenever generated files look missing, stale or conflicting.
---

# Regenerate generated code

Three generators feed this tree, and a partial run leaves it inconsistent and `flutter analyze`
misleading: run what the change needs, together. The table of what each change needs is AGENTS.md,
*A build does not run what it did not generate*.

## Steps

1. **build_runner** — Drift tables and DAOs, Riverpod providers:
   ```sh
   dart run build_runner build --delete-conflicting-outputs
   ```
2. **slang** — the translations:
   ```sh
   dart run slang
   ```
3. **The Drift schema artefacts** — only when the schema changed, in this order:
   ```sh
   dart run drift_dev schema dump lib/data/db/app_database.dart drift_schemas/
   dart run drift_dev schema generate drift_schemas/ test/data/db/schema/
   dart run drift_dev schema steps drift_schemas/ lib/data/db/schema_versions.dart
   ```
   Why not `make-migrations`: AGENTS.md, *A build does not run what it did not generate*. A
   schema change without a bumped `schemaVersion`, a migration step and a migration test is
   incomplete — stop and say so rather than generating past it (`docs/map/data.md`, *The encrypted
   database*).
4. **Verify**: `flutter analyze`, then the tests of the areas the change touched.
5. **Report** which generated files changed and whether analysis and tests passed. If a generator
   failed, show its error as it printed it.

## Notes

- Which files are generated, and that none is edited by hand: AGENTS.md, *One number lives in one
  place*.
- The plugin's ffigen bindings are reached here only through the pub cache, and are never
  regenerated from this tree (AGENTS.md, *Hard rules*).
- A logic change in a file whose `.g.dart` was built earlier can leave only the debug source hash
  stale; regenerate before committing and expect at most that hash to move.
- A full `build_runner build` that sits for minutes after its first few seconds, while a single-file
  `--build-filter` run finishes, is waiting on `.dart_tool/build/lock`: a run that was killed, or a
  second run started beside it, left the lock behind. Stop only your own `dart` processes for that
  tree, delete its `.dart_tool/build`, and run once. It takes under a minute here (2026-11-23).
  A `--build-filter` run is no substitute: a partial regeneration leaves `flutter analyze` misleading.
  The same hang, with no lock and no other run, follows a rebase or merge that brings in a `.g.dart` built in
  another worktree for a source new to this one: the tree's asset graph does not know the file as its own output,
  and `--delete-conflicting-outputs` stops at `drift_dev (lazy)` on `<file>.g.dart.types.temp.dart` and waits for
  good. Delete the tree's `.dart_tool/build` and run once (2026-12-14, B-0187's two branches joined).
- «wrote 0 outputs» does not mean the tree is current: build_runner compares with what it wrote last, not with the
  files, so a `.g.dart` put back by `git checkout` stays stale and CI's «Generators leave the tree unchanged» fails.
  Stage what it wrote before you restore anything; after such a checkout delete `.dart_tool/build` and run once
  (2026-12-17, pull requests #816 and #837).
