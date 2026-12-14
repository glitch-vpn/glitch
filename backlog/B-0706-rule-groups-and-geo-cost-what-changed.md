# B-0706: Rule groups and geo files cost what changed on each write

Domain: data
Kind: defect
Weight: gets in the way
Found: 2026-12-11, B-0169's sweep of the UI isolate
Related: B-0169, B-0702

## What happens

- `RuleRepository._joined` (`lib/data/repositories/rule_repository.dart:977`) left-joins seven tables; scopes and
  rules both join to the group, so a group scoped to K server groups with R rules reads K × R rows, more with chain
  hops. Drift re-runs it after any write to rules, groups, scopes, targets, providers or subscriptions — a
  subscription refresh too — and each of five watchers maps it again (`routing_notifier.dart:143`,
  `standard_routing.dart:386`, `inspector_controller.dart:193`, `subscription_details.dart:49`,
  `geo_group_fetcher.dart:119`). `loadGroups()` reads it again on connect, on each geo settle and on several edits.
- Every emission of the rule groups settles every geo file (`lib/data/geo/geo_group_fetcher.dart:119` →
  `GeoPipeline.settleHeld`, `geo_pipeline.dart:272`); each settle calls `loadGroups()` (`:351`) and reads every tag of
  its source twice (`geo_repository.dart:196`, `:206`; ~1 400 tags for a geosite, up to 100 000).
- After every rule write `recordGeoTagChecks` (`lib/data/geo/geo_rule_validation.dart:83`) reads every rule of the
  group and every tag of both sources, then updates rule by rule; `recordShrink` updates tag by tag
  (`geo_repository.dart:113`); `replaceGroupRules` writes rule by rule (`rule_repository.dart:478`).

All of it on the UI isolate, where the store is opened (`app_database.dart:1000`).

## What should happen

A write reads what it touched. A refresh that does not change a group's rules does not settle the geo files.

## Card

Goal: editing a rule, importing a profile of thousands of rules or refreshing a subscription with a routing profile
does not hold up the interface.
Out of scope: moving the store off the UI isolate; the rules list widget (B-0709).
Domains:
- data — 1. The groups read in narrow queries (groups with providers and subscriptions; rules; scopes; targets with
  hops) stitched in Dart, one mapped stream shared by the watchers rather than a `_group` each. 2. `settleHeld` takes
  the groups the emission already holds instead of `loadGroups()`, and is not run when the tags the rules name did
  not change; the held-or-wanted checks query `tag IN (...)` against `geo_tags_source_kind_tag`. 3.
  `recordGeoTagChecks`, `recordShrink` and `replaceGroupRules` write in batches or one set-based `UPDATE`.
Contract: none; `RuleRepository.watchGroups()` and `loadGroups()` keep their types.
Design: none. Copy: none.
Flows: the routing and geo sections `dart run tool/areas.dart --files` names.
Done when: the repository and geo tests pass; a test with a made-up profile of 5 000 rules shows one rule edit reads
no geo tag of an unnamed category; `report.md` holds the time of one rule edit and one refresh on that profile before
and after.
Base: oss at the time of launch

## Done

The pull request for `b0706`, 14 Dec 2026. Rule groups are read in four narrow queries stitched in Dart over one shared
stream that hands a paused listener only the newest groups; a geo settle takes the emitted groups and skips an address
whose categories, kind, owner and dial permission did not change; geo tag checks, shrinks and rule replacements are
set-based and batched, chunked by one shared size; geo tags match without regard to case. On a made-up profile of
5 000 rules and 1 800 geo tags: one rule edit 602 → 12 ms (5 400 → 0 geo tags read on a domain edit), one refresh
655 → 46 ms. A lookup still scans every tag of its kind inside SQLite (B-0719).

## Cost

- builder: agy (Gemini 4 Neon medium), two rounds of about 10 and 27 minutes; co-author lines restored by the
  coordinator.
- reviewer: domain-reviewer (Claude Code, Opus, xhigh) twice, 223k then 242k tokens: one blocking (a paused listener
  replayed every emission) and three should-fix (mixed-case tags never matched, optional parameters kept an old path,
  stale docs), all fixed.
