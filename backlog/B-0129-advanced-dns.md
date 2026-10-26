# B-0129: Advanced DNS

Domain: app-ui
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0072 (M6)
Depends on: B-0122
Size: M

## What happens

The DNS card is drawn in the old style.

## What should happen

K19 Advanced (NP6): allow providers, FakeIp, Domain Strategy, the servers and the user's own records.
The DNS card's logic is reused.

## Evidence

2026-10-21, the integration of the shared components: the pages draw the desktop Domain Strategy as a segmented control (`DomainStrategyCard`); only the phone uses `SettingsSelect`. The code uses the select on every shell.

2026-10-26, B-0236: a resolver the session's engine cannot read is left out of the session; the list
marks it on its row, the way a rule an engine ignores is marked (B-0021).
