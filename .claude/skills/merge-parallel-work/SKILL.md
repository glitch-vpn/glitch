---
name: merge-parallel-work
description: Bringing the branches of agents that worked in parallel into one line of history on oss — rebase and fast-forward, folding a conflict's fix into its commit with --fixup and autosquash, what to regenerate and check after, plugin registrants that change in line endings only, a worktree folder that will not delete — and how agents share one tree when worktrees are not used. Load it before merging or rebasing any worktree branch, before launching agents into one shared tree, and when removing a worktree fails.
---

# Merging parallel work

Agents in worktrees each branch from the same commit on `oss`. Bring each in by rebasing it onto
`oss` and fast-forwarding, so history stays one line; fold a fix to a conflict into the commit it
belongs to (`--fixup` and an autosquash rebase), and check each commit of a split change compiles on
its own. Git before 2.44 acts on `--autosquash` only with `-i` (`git --version` says which this is):
`GIT_SEQUENCE_EDITOR=true git rebase -i --autosquash <base>` runs it with no editor.

Bring a task's branch in with `dart run tool/merge_task.dart <branch> [--card B-NNNN] [--keep]
[--dry-run] [--worktrees <dir>]` from the main checkout on `oss`. It rebases the branch in a check
worktree, runs `flutter analyze` and the areas check on every commit and the generators and every test
folder at the tip, the goldens included (about two minutes; a card's builder judging that nothing drawn
moved let a lost line through once, 2026-12-07), and fast-forwards `oss` only when every step exited 0; then it removes the worktrees
and the branch, and with `--card` moves the card's line to Done. It prints at most ten lines and names
a log with the rest. A failed step leaves the check worktree and merges nothing; a held
`.git/merge-task.lock` means another merge is running. Never merge by a hand script that does not read
each exit code: a pipe's status is its last command's, so a failed step reads as a success and the
branch is deleted unmerged (its commits are still in the object store: `git branch recover <sha>`).

By hand, after any merge or rebase, regenerate before trusting the analyzer:
`dart run build_runner build --delete-conflicting-outputs` and `dart run slang`; a merged schema change
also needs its `drift_dev` steps (AGENTS.md, *A build does not run what it did not generate*). Then the
analyzer and the tests. `flutter pub get` in a fresh worktree can rewrite the plugin registrants under
`windows/flutter/` in line endings only: check them out again, never commit them. Two branches that
each changed a test or a fake usually both meant to — keep both. Goldens are redrawn once, after every
branch is in (the `goldens` skill).

## One tree, several agents

Until the work a worktree would build on is committed (the `task` skill, *6. Domains*), agents share
one tree, and they collide unless the briefs prevent it:

- Split by file, not by topic. Each brief lists the other agents' files and forbids opening them, and
  says that errors reported in those files are work in progress: wait and re-run, never fix.
- The same file means the same agent: send the second task to the agent already running, with
  `SendMessage`, rather than starting a rival.
- Every brief forbids `flutter test --update-goldens` (why: the `goldens` skill, *Redrawing*).
- Two `flutter test` runs at once fight over a native library's file lock (`windows-host`, *Two test
  runs share one native library*): contention, not a failure.

## A worktree that will not delete

The usual holder is the session itself: a shell whose working directory was moved into the worktree (a
`cd` into it persists between commands). `git worktree remove --force` then answers "Permission
denied" and the folder stays, empty, as "Device or resource busy". Run the next command from the main
checkout, remove the empty folder with `rmdir`, and `git worktree prune`.

Otherwise `git worktree remove` fails, or leaves the folder, while a process holds a file in it: a
`glitch.exe` started from its build, a `dartvm.exe` left by `dart run`, the Dart analysis server or a
Gradle daemon. On Windows find the holder (`Get-Process` and the paths of their modules), stop it, and
remove the worktree again. A folder gone from disk while git still lists it is cleared with
`git worktree prune`. Worktrees under `.claude/worktrees/` are gitignored.

An Android release build leaves Gradle paths past Windows' 260 characters, and `git worktree remove`
then stops at "Filename too long", unregistering the worktree but leaving the folder. Remove it with
`cmd /c "rd /s /q \\?\<absolute folder>"`, the path written out, and `git worktree prune`. A worktree that ran
`flutter pub get` holds `windows/flutter/ephemeral/.plugin_symlinks/<plugin>`, links into the shared pub cache, and
`rd` deletes a link without entering it. `robocopy <empty folder> <worktree> /MIR` and Windows PowerShell's
`Remove-Item -Recurse` go through the links and empty the cached packages themselves: on 9 Dec 2026 that emptied ten,
the core's plugin among them, and the next merge's analyzer failed on every import of them. A package left empty is
removed from the cache (only its empty folders) and `flutter pub get` fetches it again.
