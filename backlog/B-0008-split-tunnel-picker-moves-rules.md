# B-0008: A tap in the split-tunnelling picker deletes a rule it should move

Domain: app-ui, platform
Kind: defect
Weight: gets in the way
Found: 2026-09-04, the second pass over the settings (backlog item 58); the fix is in the uncommitted work (W14)
Related: B-0006

## What happens

In the committed picker the checkbox means "this value is routed", whatever the outcome. With the
header on `proxy`, an existing `direct` rule for the same app reads as checked, and a tap deletes it.
A value the listing does not carry — a hand-typed name, a browsed exe — is not shown, so it cannot be
seen or removed. Every keystroke in the search blanks the rows to a spinner for the 250 ms of the
debounce.

## What should happen

Take from the uncommitted work (`features/settings/presentation/app_picker_sheet.dart` `_shown` and
`_apply`, `features/settings/application/app_picker_controller.dart`, tests
`test/features/settings/app_picker_test.dart` and `app_picker_controller_test.dart`):

- a tap writes a rule where there is none, removes it where the outcomes match, and moves it
  (`updateRule`) where they differ, drawing the conflict state;
- values the listing lacks are folded into the list;
- the rows stay while a search re-queries.

Lift these onto the committed sheet, or better into the controller or `RoutingRulesService`, rather
than landing the old-Figma layout around them (B-0012). The exe browse — keep only the basename, which
is all a `process:` rule matches — lands only if the person keeps it: the browse line is not on the
pages.

## How to see it

`proxy` header, an existing `direct` rule for an app, tap its row: at `HEAD` the rule is gone.

## Notes

The rules are in `docs/map/app-ui.md`, *Settings in two depths*, and `docs/map/platform.md`,
*Pickers and plugins*.
