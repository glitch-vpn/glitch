# B-0589: An outside config link ends up whole in a Flutter error, and so in the log

Domain: app-ui, platform
Kind: defect
Weight: blocks a release
Found: 2026-11-26, the walk of B-0517's input barrier on the stick and the phone
Related: B-0517, B-0473

## What happens

Every `glitchvpn://import/<link>` intent logs «Could not find a generator for route
RouteSettings("/<base64 of the config>")» on Flutter's error stream, on the stick and the phone, on oss
bc545578 and on the barrier branch. Flutter's default deep linking on Android pushes the intent's URI
path into the Navigator as a route; no route matches, and the error text carries the path — the config
link, keys included. `FlutterError` reaches logcat in release builds too, so a config the user opened
from another app lands in the system log, against the rule that no config, key or link is logged.

The app reads the link itself (`MainActivity` hands it to Dart over its channel; `OsLinkListener`), so
Flutter's own route push is never wanted. `android/app/src/main/AndroidManifest.xml` declares no
`flutter_deeplinking_enabled`.

## What should happen

An outside link never reaches the Navigator and never appears in any log or error; the app's own
reader is the one way a link comes in.

## How to see it

`adb shell am start -a android.intent.action.VIEW -d glitchvpn://import/<base64url of a made-up vless>
<package>`, then the VM service's Flutter.Error stream or `adb logcat` on the app's pid.

## Notes

Expected fix: `<meta-data android:name="flutter_deeplinking_enabled" android:value="false" />` in the
activity; then the link still reaches `OsLinkListener` (walk it) and nothing is logged. Check the
Windows `glitchvpn:` handler and any other route the app takes from outside for the same push.

## Done

a17af6a1: `flutter_deeplinking_enabled=false` on `.MainActivity` and on each launcher
`<activity-alias>` (the engine reads the switch from the component the activity was started as, so a
launch from the icon goes through an alias). Cause cited from the engine on this machine:
`FlutterActivityAndFragmentDelegate.java` (`maybeGetInitialRouteFromIntent`, `onNewIntent` →
`pushRouteInformation`), `FlutterActivityLaunchConfigs.java` (the key, default true). Walked on the
phone with a made-up import link, warm and cold: the add panel still confirms it, and the app's logcat
has no route error and no part of the link. Windows passes links over its own channel and pushes no
route (read, not run). Not walked on the stick or a release build.

## Cost

| Agent | Model, effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|
| fullstack | Sonnet, own | 103k | 38 | 8 | — |
