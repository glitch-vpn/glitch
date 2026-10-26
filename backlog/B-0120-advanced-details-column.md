# B-0120: The advanced details column

Domain: app-ui, vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0071 (M5)
Depends on: B-0079, B-0096
Size: M

## What happens

The advanced shell shows connection details in the expandable `ConnectionInfoPanel`.

## What should happen

K5: duration, protocol, traffic, and the addresses with copy.

## Done

18d6e94-equivalent on oss 3b0684a..c6da8a6: the advanced home draws K12's servers table (groups by last use, servers by ping, the Automatic chip on groups of two or more, F18 menus shared with the picker, Update) and K5's details column (copy through the F1 icon button's copied state); a fold is stored per group (`providers.folded`, schema v13). Goldens advanced_home_{idle,connected}_{dark,light}. Not walked live. Follow-ups: B-0250, B-0253.
