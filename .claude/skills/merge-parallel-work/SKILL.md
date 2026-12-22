---
name: merge-parallel-work
description: Rebasing a task's branch onto origin/main before its pull request — folding a conflict's fix into its commit with --fixup and autosquash, what to regenerate and check after, plugin registrants that change in line endings only, a worktree folder that will not delete — and how agents share one tree when worktrees are not used. Load it before rebasing any worktree branch, before launching agents into one shared tree, and when removing a worktree fails.
---

# Rebasing onto main

Agents in worktrees each branch from the same commit on `main`, which tracks `origin/main`. Before its
pull request, rebase the branch onto `origin/main`. Fold a fix to a conflict into the commit it
belongs to (`--fixup` and an autosquash rebase). Git before 2.44 acts on `--autosquash` only with `-i`
(`git --version` says which this is): `GIT_SEQUENCE_EDITOR=true git rebase -i --autosquash <base>` runs
it with no editor.

A pull request that conflicts after another merged is rebased onto `origin/main` and pushed again.
Push the branch by its name (`git push --force-with-lease origin <branch>`), never `HEAD`, and only once `git status`
shows no rebase in progress: a rebase that stopped leaves `HEAD` on the base, and pushing it empties the pull request's
branch, which GitHub then closes for good (#6, 9 Dec 2026).
The coordinator opens, watches and merges pull requests; a builder never pushes. Remove the worktree
and the branch only after the pull request has merged. A rebase that stops leaves the branch as the
only copy of its commits.

After every rebase, and before a review or a push, check that the branch undoes nothing of `main`:
`git diff --diff-filter=D --name-only origin/main HEAD` lists only files the task deletes, and `git diff --shortstat
origin/main...HEAD` is about the size it was before. Where it is not, look at `git show --stat` of each commit. A
history rebuilt by hand (`commit-tree`, a tree checked out onto a new base) gives its first commit the old tree, which
puts every file `main` changed since back as it was. The tests stay green, since the ones that would fail went back too:
#825 lost 84 files of the screen reader work this way and passed 7,805 tests (22 Dec 2026). Rebase the commits instead.

By hand, after a rebase, regenerate before trusting the analyzer:
`dart run build_runner build --delete-conflicting-outputs` and `dart run slang`; a schema change
also needs its `drift_dev` steps (AGENTS.md, *A build does not run what it did not generate*). Then
`flutter analyze` and the tests `dart run tool/areas.dart --files <changed files>` names, with
`flutter test --concurrency=2`. `flutter pub get` in a fresh worktree can rewrite the plugin registrants under
`windows/flutter/` in line endings only: check them out again, never commit them. Two branches that
each changed a test or a fake usually both meant to — keep both. A golden CI reports moved is redrawn
by the pull request's own builder, who looks at every image it redraws (the `goldens` skill).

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
