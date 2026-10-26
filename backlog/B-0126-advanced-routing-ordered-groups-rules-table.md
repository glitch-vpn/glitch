# B-0126: Advanced routing: ordered groups and the rules table

Domain: app-ui, vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0072 (M6)
Depends on: B-0122
Size: L

## What happens

The Routing card is a list of groups and rules in the old style.

## What should happen

K16 Advanced (NP3): the groups in drag order, Catch All, the rules table with multi-select, the input
row and its keys, the error filter. The Routing card's logic is reused.

## Evidence

2026-10-21, B-0106: `GlitchSelect.fieldHeight` is 42 and the routing edit row is sized by it, where controls in a row are 32 or 40.

2026-10-21, B-0108: K16 draws the rules' view switch as a segmented «Table | Text»; the app has an icon button. It needs `settings.routing.viewMode.table` and `.text` in six locales, then `GlitchSegmented<RuleViewMode>` replaces `_ViewModeToggle` and the `rulesAsText` / `rulesAsList` icon roles go.

2026-10-21, the golden pass after the shared components: `settings_routing_dropdown_open_mobile_*`: the open type menu's last item is cut and a blue bar at its right edge overlaps the «proxy» chip; the rule edit row's controls are 44 tall, off the 32/40 scale.

2026-10-21, the integration of the shared components: K16 has no rule-type dropdown in the edit row: it detects the kind from what is typed and shows a kind chip. The code keeps a select (fitted at 112), so the edit row is the old design.

2026-10-26, B-0249: the user's linked groups (Rename, Delete, the toggle) are drawn in the older routing card layout, not as K16's group rows.
