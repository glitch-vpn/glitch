# B-0711: Popping a route over Home throws while Auto has picked a server

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-10, the B-0151 walk on the Redmi (debug build of `998c997b5`)
Related: B-0430, B-0644, B-0151

## What happens
With Auto choosing across providers, a route that covers Home (the notification rationale at the first Connected, in
the walk) pops and an unhandled exception is logged: «setState() or markNeedsBuild() called during build. This
UncontrolledProviderScope widget cannot be marked as needing to build…», while `_OverlayEntryWidget` is being built.
The app goes on; the error lands in the log and, in a debug build, on the console. A pinned server does not throw, nor
does a stats tick or an exit-address update under the route.

## What should happen
A route pops with no exception, whatever the providers under it did while it was up.

## How to see it
The repro, three providers and no Glitch type: a notifier, a provider that watches it, a provider that watches that,
and a consumer watching the outer one; cover it with an opaque route until `TickerMode` is false, bump the notifier,
pop. Kept outside the tree in the session that found it (not committed); written again from this paragraph. In the app:
Auto across providers, Connect for the first time on Android 13+, allow notifications on the rationale.

## Evidence
The stack: `ConsumerStatefulElement._updateTickerMode` → `ProviderSubscriptionImpl.resume` → `ProviderElement.flush` →
`_maybeRebuildDependencies` → `_performRebuild` → `_notifyListeners` → `Ref.watch` → `invalidateSelf` →
`scheduleProviderRefresh` → `_UncontrolledProviderScopeState.scheduleRefresh` → `setState`. No frame of ours.

## Notes
Cause, found by B-0151's builder: Riverpod 3.3.2 pauses every consumer under an opaque route (a `ConsumerWidget` is a
`ConsumerStatefulWidget`), and `ProviderSubscriptionImpl.resume` flushes a dirty provider during the overlay's build.
While the rationale is up, the core's selection report leaves `liveConnection` dirty (inactive, so the refresh skips
it); `statusBarSubscription` watches it; the resume flushes it and invalidates a provider mid-build. The rationale's
path (`offerNotificationRationale`) is already on `main`; B-0151 did not add it.
Not fixed with a `Future.microtask` around the pop: that hides the framework's resume. First check a newer Riverpod
for a fix to the resume flush (and its issue tracker); otherwise report it upstream with the repro. B-0644's single
`TickerMode` at the app's root can raise the same on every window show after a provider changed while hidden.
