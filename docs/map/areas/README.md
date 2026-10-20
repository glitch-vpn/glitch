<!-- ABOUT: The areas inside each domain: what a change touches, which tests show it, and which checks and
checklists walk it. The format every docs/map/areas/<domain>.yaml keeps, and how it is read. -->

# Areas

A domain is too coarse to say what a change needs: one card on one settings page would run all of
`app-ui`'s suites and every flow that names the domain. An **area** is a part of a domain that changes
on its own — a screen, a notifier, the database, the transport — with the files that are it, the tests
that show it, and the sections of the agent flows and the user checklists that walk it.

Each domain keeps its areas in `docs/map/areas/<domain>.yaml`; `repo.yaml` holds what belongs to no
product domain. `tool/areas.dart` reads them all:

```sh
dart run tool/areas.dart <base>..<head>     # what a range of commits touched, and what to run
dart run tool/areas.dart --files <path>…    # the same for named files
dart run tool/areas.dart --check            # every tracked file is in an area; every name is real
```

The browser extension's repository keeps its areas in this same format and reads them with a Node
port, `tool/areas.mjs` there. A change to the format, the commands or the output goes into both.

## The format

```yaml
domain: data
areas:
  - id: data/database
    what: The encrypted database, its schema, migrations and generated schema helpers
    paths:
      - lib/data/db/**
      - drift_schemas/**
      - test/data/db/**
    tests:
      - flutter test test/data/db
    checks: []
    checklists: [UC-06]
    risk: high      # optional; left out, the area is ordinary
```

- `id` is `<domain>/<area>`, the area in the product's words, lower case with hyphens.
- `what` is one line.
- `paths` are globs from the repository's root, matched against `git ls-files`. A file may sit in
  more than one area; the more areas, the more is run, so an area is as narrow as the code allows. A
  test file belongs to the area it tests.
- `tests` are commands, each run from the repository's root as written: the narrowest that show the
  area, never a whole domain's suite unless the area is the domain's shared ground (the kit, the
  theme, the harness), and then saying so in `what`.
- `checks` name sections of `docs/qa/agent-flows.md` as `AF-NN/<section>`, or a whole flow as
  `AF-NN`; `checklists` name items of `docs/qa/user-checklists.md` as `UC-NN`. Either may be empty.
  Each is found by its heading: `## AF-NN …` for a flow, `### AF-NN/<section> …` for a section,
  `### UC-NN …` for an item.
- `risk: high` marks an area where a mistake is quiet and costly: it runs concurrently or across
  processes (connect and disconnect, the Windows service, a worker isolate, the refresh); it crosses a
  trust boundary (key material, subscription and deep-link input, what leaves outside the tunnel); it
  is a contract other code reads (the core plugin, routing assembly, the engine lists, the provider
  contract); or it can lose a person's configs (a migration, a removal, the database key). Left out,
  the area is ordinary. No other value.

## What it is for

- **An agent** runs the `tests` of the areas its change touched, not its domains' whole suites.
- **The coordinator** writes a card's `Flows:` line from the areas the card touches, and checks after
  the work that it touched no others.
- **`qa`** walks a flow's setup and then only the named sections.
- **The model an agent runs on** follows `risk`: the `task` skill raises the effort for a change that
  touches a high-risk area.
- **CI** runs `--check`, so a new file in no area fails the build and the map is kept as the code
  grows.

A file the working tree holds and git does not yet track is matched once it is committed; until
then `--check` does not see it.
