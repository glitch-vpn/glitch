# B-0087: The app pins the new plugin and lets a regexp hold a comma

Domain: vpn, data
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0013
Milestone: B-0067 (M1)
Depends on: B-0104
Size: S

## What happens

`isWellFormedMatcher` (`lib/data/sources/rule_values.dart`) refuses `,` in a `regexp`, because the
pinned plugin splits a single tier on commas.

## What should happen

The app pins the plugin tag from B-0104, drops `,` from the refusal, and a test shows a `{2,5}`
quantifier blocks what it names.
