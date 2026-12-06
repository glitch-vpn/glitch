# B-0649: M13: Subscriptions live over time — refresh, ping, announcements, updates

Domain: data, vpn, app-ui, platform, release
Kind: idea
Weight: blocks a release
Found: 2026-12-03, the person: the release plan lost what plays out over hours and days
Related: B-0075, B-0077, B-0085, B-0134, B-0149, B-0645

## What happens

Every check so far is a snapshot of one moment. The behaviours that play out over time were never built in
full or walked: announcements keep no history; subscriptions refresh only while the app is open on Android;
an added subscription is never pinged; nothing checks for a new version of the app.

## What should happen

v1 holds up over days: the cards below are done and walked over time (a refresh that comes due, an
announcement that changes, a version that is released).

## Cards
- B-0650 A subscription just added is pinged without a tap
- B-0651 Notifications: their settings, a centre with history, and a push when one arrives
- B-0652 Subscriptions refresh in the background on Android, at their interval
- B-0149 The app tells the user a new version is out, on every install

## Audit, 2026-12-03
- Announcements: one per provider (`tables.dart:15-18, :372-389`); `applySuccess` (`subscription_repository.dart:183-234`)
  — same text keeps time and read state, a new text is unread again, no `announce` clears it; 304 and failures
  keep it. The centre marks shown items read on close. No history: a new text overwrites the old. Tests are
  snapshots; nothing changes a text while the app runs; no walk.
- Refresh: `refresh_scheduler.dart` checks every 15 min, default 12 h, hourly retries until the first success,
  the user's interval or the provider's `profile-update-interval`; starts on launch, resume, the timer, a tap,
  pull and the first fetch of an add. Android closed or backgrounded: nothing. Windows minimised: the timer
  keeps ticking (right by B-0644's rule; the comment in `refresh_lifecycle.dart` says otherwise). No test of
  `start`, `stop` or the timer.
- Ping after an add: `addConfigs` pings (`home_notifier.dart:378-399`); `addSubscription` (`:409-429`) never
  does, on any way in (link, QR, import, send to TV).
- Updates: nothing built; `docs/map/release.md:13` says an update check reads GitHub Releases.

## Done
All four cards are done: B-0650 (a subscription just added is pinged), B-0651 (notifications: settings, a centre with
history, a push), B-0652 (the background refresh on Android) and B-0149 (the app tells the user a new version is out,
and updates itself on the GitHub flavour), walked on 5 and 6 Dec 2026. Found on the way and filed for later: B-0672,
B-0673.
