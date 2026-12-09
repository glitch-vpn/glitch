# B-0629: The areas tool names every test a change can move

Domain: repo
Kind: debt
Weight: gets in the way
Found: 2026-12-02, the coordinator, after three merges failed on tests their builders were never named
Related: B-0618

## What happens

`dart run tool/areas.dart --files <paths>` names a test only when a changed file sits in that test's
area. A golden that draws one screen scrolled past another (About and Licences on the phone are the
Settings page scrolled down) depends on files outside its area, and a changed string in `lib/i18n/` names
only the parity test, though every golden that shows it moves. Builders ran what the tool named, and the
merge check found the rest.

## What should happen

The tool derives the tests from the code, not from a hand-kept list: a changed Dart file names every test
file that imports it, directly or through others; a changed string names the tests that reach a file
reading that key. Hand-written links between areas are not added for this.

## Card
Goal: `tool/areas.dart --files` names every test file whose import graph reaches a changed Dart file, and
for a changed `lib/i18n/*.i18n.json` every test file that reaches a Dart file reading a key whose value
changed, beside what the areas list today; `--check` and the areas' flows, checklists and high-risk
marks keep working.
Out of scope: changing the areas' paths or splitting them; the CI.
Domains: repo — `tool/areas.dart` and its test `test/tool/areas_test.dart`; `docs/map/areas/README.md`.
Contract: the command's output keeps its sections (Areas, High risk, In no area, Tests, Checks,
Checklists); its Tests section gains the derived files, grouped so a builder can paste the command.
Design: none.
Copy: none.
Flows: none.
Done when: tests show that a change to `lib/features/settings/presentation/settings_blocks.dart` names
`test/golden/about_golden_test.dart` and `licences_golden_test.dart`; a changed value of
`settings.reduceMotion.description` names the Settings goldens that show it and not the whole suite; an
unchanged key names nothing beyond the parity test; the run stays fast (say how long on this repo);
`flutter analyze` clean; `dart run tool/areas.dart --check` passes; the README says how the tests are
found.
Base: oss at fd38955fa

## Done
8301616 (rebased) — `tool/areas_reach.dart` scans the import, export and part lines of `lib/` and `test/`
and names every test file that reaches a changed Dart file; a changed `.i18n.json` is compared with a base
revision (`--base`, default HEAD) and names the tests that reach a file reading a changed key. A change to
`settings_blocks.dart` now names the About and Licences goldens. 2–4 s a run. The extension repository's
Node port (`tool/areas.mjs`) does not follow; that repository is not this one's.

## Cost
- fullstack, Sonnet: 135k tokens, 46 tool calls, 8 min. The coordinator read the report and ran the
  check; no blocking findings.
