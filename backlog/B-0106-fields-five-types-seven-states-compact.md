# B-0106: Fields in five types and seven states, with a compact search

Domain: app-ui
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0069 (M3)
Depends on: B-0018, B-0019
Size: M

## What happens

The app's fields predate F2.

## What should happen

F2 in `lib/core/ui/`: five types, seven states, the compact search, and a config shown on one line (the
paste field's flags), with goldens.

## Evidence

2026-10-21, the golden pass after B-0018/B-0019: `provider_card_renaming.png`: the rename field is a plain box with no `strong-muted` ring and no × and ✓ (F2 rename).

2026-10-21, after B-0018: the app has no shared F2 field. DNS, geo, routing, the app picker and add-config each build their own, at their own heights (`GlitchSelect.fieldHeight` 42, geo 32); an editable single-line field scrolls rather than ellipsising, which a `TextField` cannot do.
