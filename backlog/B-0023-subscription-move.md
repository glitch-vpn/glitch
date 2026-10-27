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

## Copy, approved 2026-10-27 (т44–т48)

`subscriptionMove.title` «New subscription address» / «Новый адрес подписки»; the rows reuse
`connectionInfo.provider`, `linkConfirm.row.name`, `subscriptionDetails.row.address`;
`subscriptionMove.row.current` «Current» / «Текущий», `subscriptionMove.row.proposed` «New» / «Новый»;
`subscriptionMove.move` «Move» / «Перенести»; `subscriptionMove.keep` «Keep current address» / «Оставить
текущий адрес»; `subscriptionMove.refused` «Can't move to a local address» / «Нельзя перенести на
локальный адрес»; an http target shows `addConfig.insecureLink`. Frames AS18, AP13, AM21 and the refusal
AS19, AP14, AM22.

## Done

b9f4a8d3..bd1d8920: a provider's `new-url`/`new-domain` is judged, offered in «New subscription address»
(AS18, AP13, AM21; the refusal AS19, AP14, AM22) and stored only on Move. A move is offered only when the
stored address and the host that answered are both https; the target meets the link host grammar and
the fetch's `NamingSource` (a local target only when origin and hops stayed on the user's network), is
re-judged on apply against the stored address, and replaces the old address's fallback and routing
profile addresses with nothing. Keep silences the provider for the session; Move applies only the
target on screen; the panel waits for the container above the home to close (route observer).
Security-reviewed twice with probes over the real transport; the conformance tests for `new-url` and
`new-domain` run. Whole suite green (2905). Open: q55 — whether a move that arrived over http is
offered with a warning instead of not at all.
