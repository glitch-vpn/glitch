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

`09b12b2`: the search keeps its rows.

| Role | Model | Effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|---|
| fullstack | opus | medium | 109k | 33 | 6.4 | 0 |
