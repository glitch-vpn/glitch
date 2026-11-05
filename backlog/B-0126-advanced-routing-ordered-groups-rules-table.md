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

## Card
Goal: Advanced routing is the pages' groups column and rules table: one ordered list of groups (drag to reorder), each with Applies to, its DNS section, ⋮ Rename/Export/Delete for own groups, New group (empty, from a file or a link), «See what applies to a server» drawer/sheet, the rules table with Table/Text, rows marked where the engine does not honour a rule (B-0021), a routing change saying «Applies on next connection» with Reconnect and a removal offering Undo (B-0127), the DNS tab gone (B-0129), and an http provider's parked profile applied by a tap with its left-out count.
Out of scope: Standard routing (B-0124, parallel); named outcomes (B-0183, after the core); the phone's pushed screens beyond what the advanced desktop and the phone's Routing screen share (B-0130 follows).
Domains: app-ui (`lib/features/settings/presentation/` routing files; `routing_card_body.dart` and `dns_card_body.dart` replaced, not kept beside), reading data/vpn through `rule_repository.dart` and `routing_plan.dart` (merged in 012e2833..90bd9140).
Contract: `lib/data/vpn/routing_plan.dart` (`groupsInForce`, `planRouting`, `PlannedDns` with a source per field) and the repository API of B-0341 step 2.
Design: K16, K17, K18, K19, K21; frames NP3–NP14, NM9–NM26 (`docs/map/design-index.md`); the pages win. Import/Export reads and writes `routing.md` text (B-0041 answered by B-0341's own groups).
Copy: merged (582e567c, e6280b84, 86d51c74, 1f0b1f55).
Flows: from `dart run tool/areas.dart --files <changed>`.
Done when: the frames' states drawn on each shell and the phone, goldens in four themes each looked at; widget tests for reorder, Applies to, the tap that applies a parked profile (and schedules its geo fetch), Reconnect and Undo; `flutter analyze` clean; areas' tests green.
Base: oss at f6c47334
