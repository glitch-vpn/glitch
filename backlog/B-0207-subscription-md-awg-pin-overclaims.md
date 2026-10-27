# B-0207: `subscription.md` says a pinned awg ignores the whole profile, where app rules and a resolver still apply

Domain: data, vpn
Kind: debt
Weight: gets in the way
Found: 2026-10-21, the review of B-0080's conformance suite
Related: B-0080, B-0199
Milestone: B-0067 (M1)
Depends on: nothing
Size: S
Lands in: glitch-vpn/docs

## What happens

`subscription.md` tells a provider that with the awg engine pinned «your routing profile and DNS
settings have no effect for that connection». The app does what `docs/map/vpn.md` settles: an `app`
rule on Android is native split tunnelling and works on awg, a provider's included; and awg's DNS
ladder takes the first plain `servers` entry, which is the provider's when the user lets provider DNS
in. Routing rules and the domain strategy do fall away.

## What should happen

The page says what the app does: with awg pinned, the profile's routing rules and domain strategy have
no effect; its Android app rules still apply, and awg takes one plain resolver. Then a conformance test
holds the corrected claim.

The person confirmed on 2026-10-21 that the page is corrected, not the app.

## How to see it

`test/data/vpn/routing_rules_service_test.dart`, «awg pin routing and domainStrategy fall away but the
split survives»; `routing_rules_service.dart:275` passes the provider's DNS with no awg gate.

## Notes, 2026-10-26

Written in glitch-vpn/docs (local main, d536614 to ea819bb), `mkdocs build --strict` green; not published until the person approves the wording and the push.

## Decision, 2026-10-26

The person pushes glitch-vpn/docs at the very end, before the release; development is not open yet. The page corrections stay local commits until then.

## Done

The pages already say what a pinned awg reads; no change needed.
