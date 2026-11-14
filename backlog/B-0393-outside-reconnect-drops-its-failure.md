# B-0393: A reconnect asked from outside the home drops its failure

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-13, M8 lane H (diagnostics wizard), `lib/app/app_container.dart` `_reconnectHome`
Related: B-0074
Milestone: B-0401 (M9)

## What happens

A routing change's Reconnect and the end of a diagnostics run put the connection back through
`HomeController.reconnect()`, bound in `app_container.dart` as `_reconnectHome` for
`routingReconnectProvider` and `diagnosticsRestoreProvider`. The `Result` it returns is awaited and
dropped, so a reconnect that fails leaves the user disconnected with no message: the home shows the
tunnel off and nothing says why.

## What should happen

A reconnect that fails says so the way the home's own connect does, with the failure's words
(`failure_text.dart`), wherever the user is when it fails.

## How to see it

Connect on a server, then make its connect fail (stop the network, or remove the server's engine from
the build), and press Reconnect after a routing change, or run diagnostics and close the result.

## Evidence

`lib/app/app_container.dart`: `await ref.read(homeControllerProvider.notifier).reconnect();` with the
result unused; `HomeController._startTunnel` returns the `Err` and records nothing in the home's state.

## Notes

The home's connect button shows the failure from the `Result` it gets back; nothing does that for the two
outside callers.

## Done

The rebased 78e5c5df: the routing reconnect returns its result, and a failure shows the home's own error
toast with `failure_text.dart`'s words wherever the user is.
