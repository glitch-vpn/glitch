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

## Card
Goal: F2 in `lib/core/ui/`: five types, seven states, the compact search and a config on one line; one
shared field replaces the hand-built ones in DNS, geo, routing, the app picker, rename and add-config.
Out of scope: Screens' structure; the add stepper (B-0112).
Domains: app-ui (`lib/core/ui/`, `inline_name_field.dart`, the settings and picker fields).
Contract: none.
Design: UI-kit F2 and its replica in `system.jsx`; F15 is not this card. The pages win.
Copy: none.
Flows: UC-01, UC-02.
Done when: component goldens of every type × state, the compact search and a one-line config; `flutter
analyze` clean; `flutter test test/core test/app test/features` green; screen goldens run and listed,
not redrawn.
Base: oss at the commit that added this section.

## Done

9f5f5fd to c5d66fc, integrated with B-0060 (eb6c6f8 to b932f9f), goldens f570354's successor. Reviewed by a domain reviewer each, findings fixed before the merge; the goldens of every screen they moved were read before commit.
