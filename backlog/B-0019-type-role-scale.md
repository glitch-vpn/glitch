# B-0019: The app's type is the old header ramp, where the pages have one role scale

Domain: app-ui
Kind: debt
Weight: gets in the way
Found: 2026-10-19, the design review's type decision
Related: B-0010, B-0018
Milestone: B-0069 (M3)
Depends on: B-0018
Size: L

## What happens

The pages settled one type scale for both products: display 24/32, headline 20/28 and title 16/24
(Tektur), label 14/20 and label-s 12/16 (Tektur 500), overline 12/16 in capitals, body 14/20 and body-s
12/16 (Fira Sans), code 14/20 and code-s 12/16 (JetBrains Mono), micro 10/12 for badges. Body 13 is
gone. `glitch_typography.dart` still holds the Figma ramp — `header1`…`header6`, `plain-*`, `code-*`,
`link-*` — and every widget names those.

## What should happen

The typography file carries the role scale, and every caller moves to a role. This is a change of
scale, not of value: it moves callers, so it is a task with its own card, not a `tokens-sync`. Each
role's mapping from the old styles is in the `glitch-design-system` skill, *Typography*.

## Notes

`test/core/theme/tokens_test.dart` holds the ramp; it changes with the scale.

## Card
Goal: `glitch_typography.dart` holds the pages' role scale and every caller names a role.
Out of scope: Any change of colour or geometry (B-0018). New components.
Domains: app-ui (`lib/core/theme/glitch_typography.dart` and every widget that names an old style).
Contract: none.
Design: the role scale on this card; each old style's role in the `glitch-design-system` skill,
*Typography*. The pages win.
Copy: none.
Flows: UC-01, UC-02.
Done when: no `header1`..`header6`, `plain-*`, `code-*` or `link-*` style is named in `lib/`;
`flutter analyze` clean; `flutter test test/core/theme` green, `tokens_test.dart` holding the role
scale; `flutter test test/golden` run and its failures listed, not redrawn.
Base: the B-0018 branch, on the same worktree after it.

## Done

181d934, 893bf3d, with B-0018's commits. `glitch_typography.dart` holds the pages' twelve roles and the
mascot's face; every caller names a role, checked against its frame; `tokens_test.dart` is a table of
each role at two scales. Cost is B-0018's.
