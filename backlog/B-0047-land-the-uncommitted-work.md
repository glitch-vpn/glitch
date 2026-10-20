# B-0047: Land the uncommitted work, in the order its analysis gave

Domain: every domain
Kind: debt
Weight: gets in the way
Found: 2026-10-20, the uncommitted work's analysis, agreed by the person
Related: B-0002, B-0003, B-0004, B-0005, B-0006, B-0007, B-0008, B-0009, B-0010, B-0011, B-0012

## What happens

The working tree holds a month of uncommitted work against the old Figma file: a design-independent
data layer worth landing, and UI the Claude Design pages have since overtaken. The two are mixed in the
same files — `home_notifier`, `data_providers`, `settings_repository`, `pubspec.yaml`, the six locales.

## What should happen

The units land one by one, in this order, each its own card and each green on its own:

1. B-0002 — the formatter's churn, alone.
2. B-0003 — schema v8 and v9, steps that name themselves, guarded columns.
3. B-0004 — providers ordered by their last use.
4. B-0005 — the engine choice and the core versions.
5. B-0006 — Clash documents pasted or picked.
6. B-0007 — the deadline, usage and ping formatting.
7. B-0008 — the split-tunnelling picker moves a rule rather than deleting it.
8. B-0009 — the shell model, the window sizing and the three-shell golden harness.
9. B-0010 — the token changes that survive the redesign.
10. B-0011 — the style guide's new rules.
11. B-0012 — what is left, kept as a reference outside the tree.

Hand-pick each unit's hunks from the working tree (`git diff -- <paths> | git apply` per path), fix,
run the generators, then the analyzer and the areas' tests. Keep the whole working tree as a patch or
a branch before the first unit lands, since `git stash` is not used here. The keys of the six locales
land only with the unit that reads them. The working tree's `docs/map/areas/app-ui.yaml` and
`data.yaml` already place the uncommitted files: each unit takes the lines for its own files, so
`dart run tool/areas.dart --check` passes on every commit.

## Notes

Each child card says what to take from the working tree and what it needs fixed first.

## Done

2026-10-20, fast-forwarded onto `oss` at `001f838`.
- **Landed:** B-0002, B-0003, B-0005, B-0006, B-0009, B-0010 and B-0011, and B-0036 with B-0009.
- **Landed in part:** B-0007 (the byte figure) and B-0008 (the search keeps its rows).
- **Parked on branches:** B-0004 and the rest of B-0007, until the screens that draw them.
- **The reference:** B-0012 keeps everything else on `wip/old-figma-ui`.

Each unit was built in its own worktree from that branch, reviewed (domain, plus security for the
database) and replayed onto one landing line. The whole suite ran there: 1314 tests, the analyzer
clean, the areas check passing. A function with no caller stayed out every time, and its card says
where it waits.
