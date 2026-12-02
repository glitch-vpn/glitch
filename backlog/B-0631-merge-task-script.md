# B-0631: One command checks and merges a task's branch

Domain: repo
Kind: debt
Weight: gets in the way
Found: 2026-12-02, the coordinator and the person, on the coordinator's context as the bottleneck
Related: B-0629

## What happens

The coordinating session merges a task's branch by hand: it adapts a scratch script, waits, reads the
log, rebases, fast-forwards, removes the worktree and the branch and moves the card's line on the board,
about fifteen times in one day. A step whose exit code was not read let a failing design index into
`oss` (2026-12-02).

## What should happen

One command in the repository does the merge of the `task` skill, *Merge*, checks every step's exit
code, merges only when all passed, and prints a summary the coordinator reads in ten lines.

## Card
Goal: `dart run tool/merge_task.dart <branch>` rebases the branch onto `oss` in a check worktree, checks
it as the `task` skill's *Merge* says, fast-forwards `oss` only when every step passed, cleans up, and
prints at most ten lines; the full log goes to a file it names.
Out of scope: writing a card's `## Done` and `## Cost`; reviews; the golden pass itself.
Domains: repo — `tool/merge_task.dart` with its test under `test/tool/`, the `merge-parallel-work` skill
(the command in place of the hand steps), `docs/map/areas/repo.yaml`.
Contract: the steps, each failing the run with its last lines and merging nothing:
1. refuse unless the main checkout is on `oss` with nothing staged; take a lock under `.git/` so two
   sessions never merge at once, and say who holds it when it is taken;
2. a detached check worktree of the branch, in `--worktrees <dir>` (default: `worktrees` beside the
   repository), rebased onto `oss`; a conflict stops with the files named and leaves the worktree;
3. for each commit of `oss..tip`: `flutter analyze` and `dart run tool/areas.dart --check`, with
   `flutter pub get` first where the pubspec changed;
4. at the tip: `dart run build_runner build --delete-conflicting-outputs`, `dart run slang` and
   `python -I tool/design/design_index.py` each exit 0 and leave no real diff (`git diff
   --ignore-cr-at-eol`; the Windows plugin registrants `windows/flutter/generated_plugin*` that
   `pub get` rewrites are restored, not counted);
5. `flutter test` of every folder under `test/` but `test/golden`; `--goldens` runs the goldens too;
6. fast-forward `oss` to the rebased tip, remove the check worktree, delete the branch and the worktree
   that held it (a folder Windows will not delete is reported, not a failure); with `--card B-NNNN` move
   that card's line on `BACKLOG.md` to the top of Done with the tip's short hash and commit it.
`--keep` leaves the check worktree; `--dry-run` checks and does not merge.
Design: none.
Copy: none.
Flows: none.
Done when: tests drive the script against a temporary git repository with the check commands replaced by
fakes: a green branch merges and is cleaned up; a failing step merges nothing and exits non-zero; a
step that prints an error but exits 0 is not trusted where its exit code is what counts, and a step that
exits non-zero fails the run whatever it printed; a rebase conflict stops; a held lock refuses; `--card`
moves the board line. `flutter analyze` clean; `dart run tool/areas.dart --check` passes; the skill names
the command.
Base: oss at c7401a2b1

## Done
9be46fc05, 4ccd5a70e — `dart run tool/merge_task.dart <branch>` rebases, checks each commit (analyze,
areas), the generators and the design index (exit codes and real diffs), runs every test outside
`test/golden` (`--goldens` adds them), fast-forwards `oss` and cleans up. Its first real runs refused two
series whose middle commits failed alone, then merged B-0628, B-0626, B-0630's design and the golden
pass. Fixed on the way: it read git's line-ending warnings as changed files.

## Cost
- fullstack, Sonnet: 113k tokens, 18 tool calls, 8 min. The coordinator fixed the stderr reading.
