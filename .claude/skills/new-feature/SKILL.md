---
name: new-feature
description: Scaffold a feature module to the project standard — Riverpod notifier, repository, presentation, i18n section and test skeletons
disable-model-invocation: true
---

# Scaffold a feature module

Creates a feature under `lib/features/<name>/` following the one layout this project uses.
Take the feature name in snake_case.

## Layout

```
lib/features/<name>/
  application/
    <name>_notifier.dart      # @riverpod Notifier/AsyncNotifier + immutable state
  data/
    <name>_repository.dart    # feature-scoped data access; talks to data/db + data/sources
  presentation/
    <name>_screen.dart
    widgets/                  # feature-local widgets only
test/
  features/<name>/<name>_notifier_test.dart
  golden/<name>_golden_test.dart
lib/i18n/strings_en.i18n.json  # add a "<name>" section
```

## Conventions to apply

**State is immutable and explicit.** One state class per notifier, with named fields for
every case the UI renders — loading, empty, error, loaded. Do not model "no data yet" and
"loaded but empty" with the same value; the design draws them differently.

**Providers are generated**, not hand-written. Annotate with `@riverpod` and let build_runner
produce them. Dependencies come in via `ref.watch`, never a global singleton.

**Repositories return typed failures**, not raw exceptions or nulls. A parse or network
failure carries which entry failed so the UI can point at it.

**Nothing platform-specific in `application/`.** Engine and platform branching belongs
behind the service layer in `data/vpn/`. The notifier asks for a capability, it does not ask
which OS it is on.

**Cross-feature widgets go to `lib/core/ui/`.** If a widget you are about to put in
`presentation/widgets/` would be useful to another screen, it starts in `core/ui/` instead.

**Strings**: add the `<name>` section to the English source first, then reference
`t.<name>.<key>`. Run `dart run slang`.

## Steps

1. Create the directories and files above with the notifier, state class, repository
   interface and screen stub wired together — a scaffold that compiles and renders an empty
   state, not a pile of TODOs.
2. Add the i18n section and regenerate translations.
3. Add the notifier test with `ProviderContainer` + overrides, and the golden test using the
   shared `pumpScreen` harness (3 breakpoints × `DarkTheme` + `Light Neutral`).
4. Register the route/tab if the feature is reachable from the shell.
5. Run `dart run build_runner build --delete-conflicting-outputs`, `flutter analyze` and
   `flutter test`, and report the result.

Do not scaffold speculative files. If the feature has no repository, skip `data/`.
