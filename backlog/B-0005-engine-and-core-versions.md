# B-0005: Land the engine choice and the core versions in the data layer

Domain: vpn, data
Kind: debt
Weight: gets in the way
Found: 2026-10-20, the uncommitted work's analysis (W5)
Related: B-0003, B-0021

## What happens

The uncommitted work moves `availableEnginesProvider` down from the home feature into
`lib/data/data_providers.dart` (a feature never imports another), adds `coreVersionsProvider` and
`VpnService.coreVersions()`, `SettingsRepository.setEngineMode` (deliberately not validated on write),
`engineFor` in `engine_support.dart` used by engine selection, and `splitTunnelKindFor` in
`routing_rules_service.dart`. `engine_selector_test.dart` and `desktop_settings_test.dart` exercise it.

## What should happen

Take the data and vpn halves; leave the old-Figma settings rows (B-0012). Land `desktopAdvanced` and
`setDesktopAdvanced` in the settings repository and `AppPreferences` with it, after B-0003's v8.

Fix before landing: `splitTunnelKindFor` was inserted between `offerableRuleKinds` and that function's
doc comment, so lines 32–39 of `lib/data/vpn/routing_rules_service.dart` are one comment glued to the
wrong function and `offerableRuleKinds` has none. Put the comment back on its function.

## Notes

Pinning an engine changes connect behaviour: walk AF-01/connect and AF-02/connect with each engine
the binary links. With an engine pinned, a server whose link that engine cannot run is shown disabled
with the reason («AmneziaWG does not support vless»), never dropped; `supportsLink(engine, link)` is
backed by the scheme table in `docs/map/vpn.md`, *Choosing an engine*. The pages decide how a
disabled row looks. The engine control shows limits on the affected rule rows, not as a warning in the
setting (B-0021).

## Done

`fe27d4b`, `7b9f76d`: `availableEnginesProvider` in the data layer, `engineFor` in `selectEngine` (equal to the old choice in all 4096 cases the review ran), and `desktopAdvanced`. The core versions and `setEngineMode` had no caller and went to B-0058 and B-0059; `splitTunnelKindFor` stayed out for the same reason.

## Cost

From the agents' notifications.

| Role | Model | Effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|---|
| domain-dev | opus | medium | 143k | 41 | 10.9 | 0 |
| domain-reviewer | opus | xhigh | 107k | 35 | 5.0 | 0 (1 should-fix, resolved by holding the API back) |
