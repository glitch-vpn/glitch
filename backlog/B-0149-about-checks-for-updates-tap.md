# B-0149: About checks for updates on a tap

Domain: platform, release
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0075 (M11)
Depends on: B-0058
Size: S

## What happens

There is no update check.

## What should happen

About › Check for updates reads GitHub Releases, and nothing else, when the user taps it.

## Notes

Decided by the person on 2026-10-20 (D-2): the check runs only on a tap. It is not traffic the app
starts on its own, so CLAUDE.md's list does not change.
