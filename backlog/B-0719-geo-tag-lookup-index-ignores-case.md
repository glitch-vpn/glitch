# B-0719: A geo tag lookup scans every tag of its kind, since the index does not ignore case

Domain: data
Kind: debt
Weight: gets in the way
Found: 2026-12-14, B-0706's second review, `lib/data/repositories/geo_repository.dart` (`wantedButNotHeld`,
`heldButNotWanted`) and `lib/data/geo/geo_rule_validation.dart` (`_storedInventoryForTags`)
Related: B-0706, B-0169

## What happens
B-0706 made the geo tag lookups ignore case by comparing `lower(tag)`, which is right, but the index
`geo_tags_source_kind_tag` is on `tag` as stored, so SQLite narrows only by source and kind
(`SEARCH … (source_id=? AND kind=?)`) and reads every tag of that kind for the source — up to about 100 000 — on each
lookup. No row reaches Dart, so the cost stays inside SQLite.

## What should happen
The lookup uses an index all the way to the tag: an index on `lower(tag)`, or the column declared with NOCASE, in a
schema step with its migration (`drift_dev schema dump`, `generate`, `steps`; AGENTS.md).

## Notes
Measure first on the phone with a geo file of many categories: if one lookup stays under a frame, this can wait.
