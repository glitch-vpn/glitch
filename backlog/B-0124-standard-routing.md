# B-0124: Standard routing

Domain: app-ui, vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0072 (M6)
Depends on: B-0122
Size: L

## What happens

Routing is an advanced-only editor; there is no Standard depth.

## What should happen

K16 Standard (NS2): the toolbar, Routing mode, the Bypass and Block lists, presets, provider groups,
Priority, and «N more rules in Advanced mode». Standard never rewrites what it cannot show.

## Evidence

2026-10-21, B-0105: K17 turns the geo refresh into the F1 loader while it downloads; the screen still spins a `GradientRing` around a 40 secondary-icon and never sets `loading`.

2026-10-21, the golden pass after the shared components: `settings_routing_*` mobile: the descriptions under Catch All and Give my rules priority wrap to 2-4 lines; collapsed groups point their chevrons left, which F19 forbids.

2026-10-21: on the desktop shells the geo file card uses the phone's layout (refresh in the header, not beside the field); in the rule rows a 24 chip sits beside a delete button of about 26.

## Card
Goal: Standard routing as the pages draw it (K16 Standard, NS2, NM3): the routing mode, Bypass VPN / Through VPN / Block lists, the provider rules with Priority, the DNS server choice with its presets (B-0128), and the Add rule wizard (B-0125, NS3–NS5, NM4, NM5); Standard never rewrites what it cannot show.
Out of scope: Advanced routing (B-0126, parallel); named outcomes.
Domains: app-ui (new Standard routing files under `lib/features/settings/presentation/`), reading `routing_plan.dart` and the B-0341 repository API; `setStandardDns` for the DNS choice.
Contract: as B-0126's; Standard's Priority is `reorderGroups` with the default group first or last.
Design: K16 (Standard), K19 (DNS server in Standard), frames NS2–NS6, NM3–NM6; the pages win.
Copy: merged (86d51c74 `settings.routing.mode.*`, `.list.*`, `.wizard.*`, `.dns.*`).
Flows: from `dart run tool/areas.dart --files <changed>`.
Done when: the frames drawn on each shell and the phone, goldens in four themes each looked at; tests that Standard leaves rules it cannot show untouched and that the wizard writes each kind; analyze clean; areas' tests green.
Base: oss at f6c47334
