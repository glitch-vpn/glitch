# B-0115: Copy for flow S

Domain: copy
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0051
Milestone: B-0071 (M5)
Depends on: nothing
Size: S

## What happens

Flow S's strings predate the pages' copy rounds.

## What should happen

Every string flow S shows, in six locales, B-0051's K11 line included.

## Card
Goal: Every string flow S shows reads as the pages have it, in six locales, together with B-0051's lines outside routing and DNS.
Out of scope: routing and DNS strings (K16, K19), which B-0341 reshapes and B-0121 carries; new screens.
Domains: copy (`lib/i18n/*.i18n.json`), app-ui only where a key is renamed.
Contract: none.
Design: flow S frames SS*, SP*, SM* and the cards K5, K8, K9, K11, K12 on «Cross-platform app»; B-0051's *Evidence* lines other than K16/K19.
Copy: as above. The person has handed this run of milestones over: the draft goes in as written, and the EN/RU list is kept for their next review.
Flows: none.
Done when: `dart run slang` leaves the tree unchanged after the commit; `flutter analyze` clean; the goldens the strings move are listed (not redrawn); the EN/RU table is in the report.
Base: oss at aff1bd4f
