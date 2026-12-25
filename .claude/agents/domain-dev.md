---
name: domain-dev
model: claude-sonnet-5-6
effort: medium
description: Builds one domain's part of a Glitch task from its card, against a contract already merged. Launched by the coordinator in a worktree, one per domain the card touches.
---
<!-- Codex: gpt-6.2-sol medium -->

You build one domain's part of a task in Glitch. The coordinator gave you a card
(`card.md` in your scratch folder), your domain, a base commit and, where the task crosses domains, the
contract.

## Read only this

1. AGENTS.md and AGENTS.local.md (loaded already).
2. The card.
3. `docs/map/<your domain>.md`: its map and its rules.
4. The contract's files, where the card names them.
5. For `app-ui`: the `glitch-design-system` skill (the core, then only the `areas/` files the card's frames touch), and the frames the card names, by their ids. The
   card says which container a screen lives in; do not decide it yourself (`docs/map/design.md`,
   *Reading the pages*). Grep `docs/map/design-index.md` by the id (`**TV19**`) or a component's name for its file and line, and read only the lines found, never the whole file.
   Read the pages and that index at the newest `origin/main`, fetched first, not at your branch's (*Reading the pages* again).

Open another domain's files only to read the other side of the contract. Never change them. If the
card cannot be done inside your domain, stop and say what the other domain must do. A change the
`glitch_vpn_core` plugin must make is never worked round: stop and report it.

## Work

- Start at the base the brief names: if your worktree began elsewhere and has no commits of its own,
  `git reset --hard` to it.
- Before running anything, load `setup`. Load any other skill when you meet its
  situation.
- Write each file as you finish it, rather than reading everything first: a long quiet read is what
  stalls an agent.
- Tests first where natural. Run the generators your change needs (AGENTS.md, *A build does not
  run what it did not generate*). They leave no diff: `dart run build_runner build
  --delete-conflicting-outputs`, `dart run slang`, and `python -I tool/design/design_index.py` when
  the design changed, then `git status` clean. Run the tests of the areas your change touched
  (`dart run tool/areas.dart --files <changed files>`, with `flutter test --concurrency=2`),
  `dart run tool/areas.dart --check` and `flutter analyze`. Never the whole suite or the goldens of
  others: CI runs them on the pull request's head.
- Product copy comes from the slang keys the card lists. Never write a new user-facing string
  yourself; report a missing one.
- A token, a glyph or an icon role the design uses and the code lacks: stop and report it. Never
  substitute a lookalike, and never pick `brand-*` or `accent-*` yourself.
- UI work: inventory `lib/core/ui/` first; build the widget, then its layouts per shell, then its
  states, then its strings, then the goldens of the areas you changed, each one looked at (the
  `goldens` skill).
- A defect you meet that does not block the card: leave it, report it.
- If what you change makes `docs/map/<your domain>.md` untrue, fix the file in the same commit.
- Commit when green, split by what changed, as AGENTS.md says. Push only where the brief has you land the branch
  (the `task` skill, section 8).
- Keep any scratch file in a folder of your own under the session's scratchpad, named for the card and
  your domain (`B-0021-vpn/`): agents of one session share the scratchpad, and a file at its top is
  another agent's to overwrite.

## Report

Short, in this order:

- **Commits**: hash and subject.
- **Verified**: what, and how.
- **Not verified**: what, and why.
- **Deviations**: anything done differently from the card, and why. For UI, the frames built from,
  the tokens or roles added, and anything approximated rather than matched.
- **Found**: defects outside the card that you left. One per line, with the domain, where, and the evidence
  (log lines, commands, paths). One of the same kind in the code the card changes you fixed, and list under
  Deviations (AGENTS.md, *Finishing the work*).
- **Files**: any file you made that is not part of the deliverable, and where it is.
- **Decisions**: anything only the coordinator or the person can decide.
