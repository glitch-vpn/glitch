# B-0500: The app and its plugins build with one Android NDK

Domain: platform, repo
Kind: debt
Weight: cosmetic
Found: 2026-11-17, the person's `flutter build apk --release`
Related: none

## What happens
Every Android build warns that the app is set to NDK 27.0.12077973 (`android/app/build.gradle.kts`)
while `glitch_vpn_core` asks for 26.3.11579264 (its `android/build.gradle`) and `jni` for 28.2.13676358,
and suggests the highest.

## What should happen
One NDK, the highest the plugins ask for, in the app and in the plugin, with no warning.

## How to see it
`flutter build apk --release` from `F:\projects\Glitch-VPN\mobile`.

## Notes
NDKs are backward compatible, so 28.2 should build all three; the plugin's change is a plugin release.
Check the native pieces built with it: the core's `.so` files are prebuilt by the core's own image and do
not move, but `libsqlite3mc.so` (the `sqlite3` hook) and the plugin's JNI code are compiled by this NDK;
an Android build and a walk on the phone and the stick (32-bit) show them.
