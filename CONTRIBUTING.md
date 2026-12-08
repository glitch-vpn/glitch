# Contributing

## Build and test

```sh
flutter pub get
flutter analyze
flutter test
```

A change to a source a generator reads needs that generator run first, and its output committed. The table is in
[AGENTS.md](AGENTS.md), under *A build does not run what it did not generate*:

```sh
dart run build_runner build --delete-conflicting-outputs   # Drift tables, Riverpod providers
dart run slang                                             # lib/i18n/*.i18n.json
```

## Where the rules are

- [AGENTS.md](AGENTS.md) holds the rules for every change, whoever writes it.
- [docs/map/](docs/map/README.md) has one file per domain, with its rules and traps.
- [docs/code-style.md](docs/code-style.md) says how code is written.

## Commit messages

The subject says what the change does, in the imperative: `Keep a user's block rule when a provider's group arrives`.
The body is prose: what was wrong, what is true now, and why. One thing per commit.

## Pull requests

Open a pull request against `main`. Contributions are under MPL-2.0, the licence of the sources, with no contributor
licence agreement.

Never paste a subscription link, a config or a key in an issue or a pull request.
