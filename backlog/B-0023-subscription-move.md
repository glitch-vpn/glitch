# B-0023: A provider's `new-url` and `new-domain` are read and acted on by nothing

Domain: data, app-ui
Kind: debt
Weight: gets in the way
Found: 2026-08-21, the contract audit (38a)
Related: B-0001, B-0022
Milestone: B-0067 (M1)
Depends on: B-0107
Size: M

## What happens

The contract says `new-url` and `new-domain` move a subscription, the user confirming first. The
refresher produces `RefreshOutcome.move`, and nothing reads it.

## What should happen

A move is offered to the user and applied on their word. The confirmation judges the target before it
stores anything, not only displays it: the local-address rule keys off the stored subscription
address, so a move to a local address would permanently unlock local `autorouting`, geo and
`fallback-url` addresses for that provider.

## Scope, 2026-10-20

The confirmation is not drawn on the pages yet: it goes to the design through the coordinator before it
is built.

## Evidence

2026-10-21, B-0080: nothing reads `PendingMove` from `SubscriptionRefresher.refresh` (no caller reads `.move`), so a `new-url` or `new-domain` is never offered; the stored URL does stay unchanged, which the conformance suite holds.

2026-10-21, B-0080: a skipped test in `test/conformance/subscription_page_conformance_test.dart` holds this card's claim and reaches the missing API through `as dynamic` (a guessed name); the card that fixes it replaces that call with the real one and removes the skip.
