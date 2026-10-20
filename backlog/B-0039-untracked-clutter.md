# B-0039: Untracked folders in the checkout that nothing ignores

Domain: repo
Kind: debt
Weight: cosmetic
Found: 2026-10-20, the restructure inventory
Milestone: B-0076 (M10)
Size: S

## What happens

`androidTest/` at the root, `test/kotlin/`, an empty `test/drift/` and `node_modules/` sit in the
working tree, untracked and not ignored, so `git status` lists them and a `git add -A` would take them.

## What should happen

Each is moved to where it belongs, deleted, or ignored — whichever the person says.
