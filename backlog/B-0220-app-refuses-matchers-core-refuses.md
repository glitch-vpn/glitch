# B-0220: The app accepts a rule the core now refuses, so one entry fails every connect

Domain: data, app-ui
Kind: defect
Weight: blocks a release
Found: 2026-10-21, core lane A
Related: B-0088, B-0087
Milestone: B-0067 (M1)
Size: S

## What happens

The core refuses a start carrying a comma inside a `domain:`, `full:`, `keyword:` or bare domain matcher,
or a regexp with a space next to a comma (core `routing.Profile.Validate`). The app accepts any matcher
string (`lib/data/sources/routing_profile.dart:150-195`), so one such entry, typed or delivered, fails
every connect once the app pins the new core.

## What should happen

The app refuses or splits such an entry when a profile arrives or the user edits a rule, naming it as
B-0025's 38k asks; a provider's profile carrying one is refused whole, as now.

## Notes, 2026-10-21

Built on the M1 data batch: the app already refused a comma in domain, full, keyword, app and process
values, and a delivered group whole; the new rule is the regexp one (a space next to a comma). That
commit drops the app's own regexp comma refusal, which is safe only once the app pins a plugin that
sends a single tier as `routingTiers`, so it waits on branch `hold/b0220-regexp-comma` (3754653) for
B-0087. Still open: the editor marks a refused rule but names no reason; the reason needs copy in six
locales (the next copy batch).

## Notes, 2026-10-23

The inline rule editor (`_RuleEditRow`) now names why a refused matcher cannot be committed
(`settings.routing.invalid.comma`, `regexpSpace`, `other` via `matcherFault` / `RuleDraft.fault`). Only
cherry-picking `hold/b0220-regexp-comma` (`3754653`) remains, waiting on B-0087 (`v0.2.0` plugin).

## Done

`isWellFormedMatcher` refuses exactly what the core refuses (a comma in domain/full/keyword, a regexp with a space beside a comma, a {2,5} quantifier taken), the editor names the reason, a provider's profile carrying one is refused whole, a stored one is left out at session assembly.
