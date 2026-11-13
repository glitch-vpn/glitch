# B-0119: The advanced servers table

Domain: app-ui, data
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0050, B-0395
Milestone: B-0071 (M5)
Depends on: B-0108, B-0057, B-0079
Size: L

## What happens

The advanced shell has no servers table.

## What should happen

K12: the groups, the Automatic chip, the in-use panel, F18's menus (rename and delete the user's own,
refresh) (SP1, SP2). Whether a fold survives a restart is B-0050's answer.

## Done

18d6e94-equivalent on oss 3b0684a..c6da8a6: the advanced home draws K12's servers table (groups by last use, servers by ping, the Automatic chip on groups of two or more, F18 menus shared with the picker, Update) and K5's details column (copy through the F1 icon button's copied state); a fold is stored per group (`providers.folded`, schema v13). Goldens advanced_home_{idle,connected}_{dark,light}. Not walked live. Follow-ups: B-0250, B-0253.
