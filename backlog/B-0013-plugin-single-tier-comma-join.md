# B-0013: The plugin comma-joins a single routing tier, so a regexp may not hold a comma

Domain: vpn
Kind: debt
Weight: gets in the way
Found: 2026-08-11, the M5 security review; still present in the pinned plugin `5db996b` on 2026-10-20
Milestone: B-0068 (M2)
Size: S
Lands in: glitch_vpn_core_plugin, then a new ref here

## What happens

The plugin's `VpnRouting.toOpts()` writes a single included tier's `proxyRules`, `directRules` and
`blockRules` as `bucket.join(',')`, and the core splits them on commas. A matcher holding a comma — a
`regexp:` with a `{m,n}` quantifier — becomes two broken matchers. The multi-tier path JSON-encodes its
lists and is safe; the single tier is the default shape. The app refuses `,`, `\n` and `\r` in a
`regexp` (`isWellFormedMatcher`, `lib/data/sources/rule_values.dart`), which closes the hole and also
refuses every legitimate quantifier.

## What should happen

The single-tier `toOpts()` JSON-encodes its lists as the multi-tier path does. The change lands in
`glitch-vpn/glitch_vpn_core_plugin` and comes back as a new ref; then the app drops the comma
restriction on `regexp`, with a test that a `{2,5}` quantifier blocks what it names.

## How to see it

The plugin's `lib/` source in the pub cache, `VpnRouting.toOpts()`, at the pinned ref.

## Scope, 2026-10-20

This card is the plugin's half. The core drops its CSV keys in B-0088; the app pins the new ref and
drops its comma refusal in B-0087.

## Done

In `glitch_vpn_core_plugin` main, 2026-10-21 (d438d5a to 7310b8f, lane P1); the app follows when it pins the plugin (B-0087).
