# B-0650: A subscription just added is pinged without a tap

Domain: app-ui, data
Kind: defect
Weight: gets in the way
Found: 2026-12-03, the M13 audit
Related: B-0649, B-0375

## What happens

A server added by a link or a config is pinged at once (`addConfigs` → `_measureAfterAdd` →
`measureGroupPings`, `lib/features/home/application/home_notifier.dart:378-399`). A subscription added by any
way in — a link, a QR code, an import link, Send to TV — is fetched (`addSubscription`, `:409-429`) and never
pinged: its servers show no latency until the user taps the pulse.

## What should happen

When an added subscription's first fetch brings servers, they are pinged as an added server's are, the same
way (one mechanism: `_measureAfterAdd`).

## Card
Goal: a subscription's servers are pinged once its first fetch after the add brings them, on every way in.
Out of scope: pinging after a later refresh.
Domains: app-ui — `addSubscription` in `home_notifier.dart` calls the same after-add measure once the first
fetch succeeds with servers.
Contract: none.
Design: none.
Copy: none.
Flows: the add flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: a test adds a subscription whose fetch brings servers and sees them measured without a tap (fails
before), and one whose fetch fails sees no ping; named tests pass; `flutter analyze` clean;
`tool/merge_task.dart <branch> --dry-run` passes.
Base: oss at the commit this card lands on

## Done
79e9d069d — an added subscription whose first fetch brings servers starts the same after-add measure a pasted config gets, on every way in. The first merge failed on an ungenerated `home_notifier.g.dart` (a private method changed in an `@riverpod` class); CLAUDE.md's generator table now says any line of the class counts.

## Cost
- fullstack, Sonnet: 78k tokens, 7 tool calls, 1 min; the coordinator regenerated and re-merged.
