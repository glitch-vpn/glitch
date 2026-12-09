# B-0652: Subscriptions refresh in the background on Android, at their interval

Domain: data, platform
Kind: idea
Weight: gets in the way
Found: 2026-12-03, the person and the M13 audit
Related: B-0649, B-0645, B-0644

## What happens

On Android nothing refreshes a subscription while the app is closed or in the background: the scheduler runs
only while the interface is up (`lib/app/refresh_lifecycle.dart`, stopped on pause and hide; no WorkManager or
any worker in the app). A subscription that renews, changes its servers or ends is seen only when the app is
opened. On Windows the timer keeps ticking while minimised, as it should (only drawing depends on the window
being seen), though the comment in `refresh_lifecycle.dart` says otherwise. No test covers the scheduler's
`start`, `stop` or its timer.

## What should happen

On Android a subscription refreshes in the background at its interval (the user's, else the provider's
`profile-update-interval`, else 12 h; Android's floor for periodic work is 15 minutes), through the same
refresher as in the foreground, with no traffic beyond what CLAUDE.md allows (the subscription addresses the
user gave). The geo files keep `backgroundWifiOnly`.

## Notes

Plan first: a background Dart isolate on Android (WorkManager through a plugin, licence checked, or the VPN
service's own process while it runs) that opens the database and runs the refresher; what happens while the
VPN is connected (the fetch goes through the tunnel) and while it is not; the battery and Doze limits.

## Done
Built in `8d06ccb68` (a WorkManager worker in the app's Kotlin, `BackgroundRefreshWorker.kt`, running the same
refresher through `lib/app/background_refresh.dart`) and walked end to end on 5 Dec 2026 with B-0651: the worker fetched
and posted on the phone, with and without the VPN, and on the stick (`5d1e3795a`; B-0651's card, walk 4 and after).
B-0659 turned out to be the earlier walk never reaching the worker; B-0660 (a schedule stranded after the clock goes
back) was fixed in `7c0d8ca06`.
