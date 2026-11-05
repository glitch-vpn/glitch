# B-0121: Copy for flow N

Domain: copy
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0051
Milestone: B-0072 (M6)
Depends on: nothing
Size: M

## What happens

Flow N's strings predate the pages' copy rounds.

## What should happen

Every string flow N shows, in six locales, B-0051's K14-K19 lines included.

## Card
Goal: Every string flow N draws exists in six locales before its screens are built: the settings tabs and columns (K13), Mode «Standard / Advanced» (B-0020), the engine control (K14, B-0059), Connection (K15), Standard routing with its DNS choice and presets and the Add rule wizard (K16, K19, NS2–NS6), Reconnect and Undo (B-0127), About and the core's versions (K20, NS7, NP7), and B-0051's K14–K19 lines.
Out of scope: what 582e567c and e6280b84 already added for B-0341 (check before adding); the announcement inbox and the TLS select (their frames are being drawn); the screens themselves.
Domains: copy (`lib/i18n/*.i18n.json`), app-ui only where an existing key is renamed.
Contract: none.
Design: flow N on «Cross-platform app» (NS*, NP*, NM*) and cards K13–K21; `docs/map/design-index.md` gives the files.
Copy: as above. The person has handed this run of milestones over: the draft goes in as written; the EN/RU list is kept for their next review.
Flows: none.
Done when: `dart run slang` leaves the tree unchanged after the commit; `flutter analyze` clean; `translation_parity_test` green; renamed keys' readers updated; the goldens the changes move are listed, not redrawn; the EN/RU table in the report.
Base: oss at a4f07317
