# B-0044: The autorouting address is dialled even after the user switched the provider's group off

Domain: data
Kind: defect
Weight: gets in the way
Found: 2026-08-17, backlog "Open, needs Max"
Related: B-0043

## What happens

The refresh consults the provider's own switch (`routing-enable`) but not `RuleGroups.enabled`. A user
who refused a provider's rules still has the device contact the provider-named address, and the rules
written to disk for a group that is not applied. Harmless for an inline payload; for a fetch, it is a
request the user's "no" did not stop.

## What should happen

A group the user switched off fetches nothing from its `autorouting` address.

## How to see it

Switch off a provider group whose subscription names an `autorouting` address; trigger a refresh; the
address is requested.

## Card
Goal: A provider group the user switched off fetches nothing from its `autorouting` address, and no
rules are written to disk for it.
Out of scope: Showing the addresses a response names (B-0043, waiting on the person). The provider's
own `routing-enable` switch, which already works.
Domains: data (`lib/data/net/subscription_refresher.dart`, `lib/data/sources/routing_delivery.dart`).
Contract: none.
Design: none.
Copy: none.
Flows: UC-06, UC-07.
Done when: a test reproduces the request with the group off, then passes with none made; a group
switched back on fetches on the next refresh; `flutter test test/data/net test/data/sources
test/conformance` green; `flutter analyze` clean.
Base: oss at the commit that added the public cards' sections.

## Done

1490841 to a54d0ae. The refresh skipped a switched-off group's carrier only after the first round; two
reviews then found that the skipped response's validators made a re-enabled group keep stale rules
behind a 304, and that a group switched off during the fetch still took the profile. The switch is now
read inside the write's transaction, a set-aside carrier keeps the stored validators, and a store that
cannot say reads as off. Rules already held are kept while the group is off, not applied.

## Cost

fullstack (Opus, medium): 155k tokens, 53 tool calls, 14 min over two rounds. domain-reviewer (Opus,
xhigh): 118k tokens, 42 calls, 8 min, one blocking finding. security-reviewer (Opus): 80k tokens, 26
calls, 4 min, two warnings.
