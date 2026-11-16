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
