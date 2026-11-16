# B-0480: On a slow device the first launch leaves the store unavailable until a restart

Domain: data
Kind: defect
Weight: blocks a release
Found: 2026-11-16, the TV stick walk of B-0468 (qa), oss c821fd57, a fresh install of `io.github.glitchvpn.debug`
Related: B-0468, B-0469

## What happens

On the TV stick's first launch, reading the database key through `flutter_secure_storage` (the Android
keystore) takes longer than the 10 s timeout in `openEncryptedDatabase`. The open fails with
`DatabaseKeyUnavailable` (`app_database.dart:768`). drift's `LazyDatabase._awaitOpened` keeps that failed
open, so every query in the process fails until the app restarts. Adding a config does nothing, and says
nothing. The key had been written all the same (`FlutterSecureStorage.xml`), and after a force-stop the
store opened and the add worked.

## What should happen

A slow first key read does not lose the session. The open waits long enough for a slow keystore, or
retries once it fails, so a failed open is not kept for the process. An add that cannot be saved tells
the user so.

## How to see it

Fresh install on the stick (Android TV 10, 1 GB), start, add a config.

## Done, 2026-11-16

b81e3c5e: the key read waits `databaseKeyReadTimeout`, 60 s, because drift's `LazyDatabase` keeps a failed
open for the life of the process. A channel that never answers still ends in `DatabaseKeyUnavailable`.
A fake keystore answering after 15 s reproduced the failure first, under `fakeAsync`. `test/data/db` passes
149 tests. Read from the code, a failed save is not silent: configs show «N could not be saved» and
subscriptions the store-failure message. Neither was walked. The fresh install on the stick is walked
with the TV milestone. Not taken: a retry wrapper around `LazyDatabase`, which would be its own card if
60 s ever proves too long.

## Cost

fullstack (Sonnet): 91k tokens, 24 calls, 4 min. No separate review: the coordinator read the diff whole.
