# B-0008: The split-tunnelling picker picks one value, where K18 manages a group's apps

Domain: app-ui, vpn
Kind: debt
Weight: gets in the way
Found: 2026-09-04, the second pass over the settings (backlog item 58); rewritten 2026-10-20, when
B-0047 found the defect lives only in the uncommitted picker
Related: B-0012, B-0021
Milestone: B-0072 (M6)
Depends on: B-0107
Size: M

## What happens

The committed `AppPickerSheet` picks a single value for one rule draft: no checkboxes, no outcome
header, no group. K18 on the Cross-platform page («Раздельное туннелирование» — the rule type, the
app row, the drawer and the sheet) manages a group's apps: each row checked when its app has a rule,
under an outcome header.

The uncommitted work on `wip/old-figma-ui` built such a picker against the old Figma file and carried
a defect: the checkbox meant "this value is routed" whatever the outcome, so with the header on `proxy`
a tap on an app with a `direct` rule deleted the rule.

## What should happen

Build K18's picker against the pages, with the rule the defect taught:
- a tap writes a rule where there is none, removes it where the outcomes match, and moves it
  (`updateRule`) where they differ, drawing the conflict state;
- values the listing does not carry, such as a hand-typed name, are folded into the list;
- the decision lives in the controller or `RoutingRulesService`, never in the sheet.

`docs/map/app-ui.md`, *Settings in two depths*, already states the picker as it is meant to be built.

## Notes

Landed already, by B-0047: the rows stay while a search re-queries (no spinner after the first load).
The exe browse is not on the pages; it waits for the person's word.

## Cost of the part landed

`e0a4da9`: the search keeps its rows.

| Role | Model | Effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|---|
| fullstack | opus | medium | 109k | 33 | 6.4 | 0 |

## Evidence

2026-10-21, the golden pass after B-0018/B-0019: `app_picker_few_mobile_dark.png`, `app_picker_rows_mobile_*.png`: a stray 1px vertical line runs down the left edge below the last row, and each row's bottom border curls up at its right end. K18 draws a 56 row with a 32 disc, a `code-s` subtitle and a checkbox; the app's row has a 24 icon, a `bodyS` subtitle and no checkbox.

2026-10-26, the golden pass after the add flow: `app_picker_*_mobile_*`: under the last row a divider and an empty bordered area with a vertical line at x=16, y 685-828 (in the earlier images too).

## Card
Goal: Split tunnelling manages a group's apps as K18 draws it (NP5): a list of the group's app rules with their type, added from a picker that selects several apps at once, in a drawer on the desktop and a sheet on the phone, the long list lazy (`GlitchPanelContent.slivers`).
Out of scope: process rules on the desktop beyond what K18 draws (B-0345).
Domains: app-ui (`app_picker_panel.dart`, `app_picker_controller.dart`, the group's Split tunneling row), vpn only where the rule kinds are read.
Contract: none beyond the B-0341 repository API.
Design: K18, NP5 and the phone's group screen; the pages win.
Copy: merged (`settings.routing.chooseApps`, `chooseProcesses`, `splitTunneling`).
Flows: from `dart run tool/areas.dart --files <changed>`.
Done when: adding several apps writes one rule each, removing one removes its rule; drawn on each shell and the phone, goldens looked at; analyze clean; areas' tests green.
Base: oss at 5d0bf71b
