# B-0523: The plugin's CI never runs its Kotlin tests

Domain: vpn
Kind: debt
Weight: gets in the way
Found: 2026-11-23, the review of B-0408 (the plugin's `.github/workflows/ci.yml`)
Related: B-0408

## What happens

The plugin's CI runs `flutter analyze` and `flutter test` only, so its Kotlin unit tests
(`InstalledAppsFilterTest`, `InstalledAppsListingTest` and those after them) run only when someone runs
Gradle by hand.

## What should happen

The plugin's gate runs `example/android/gradlew :glitch_vpn_core:testDebugUnitTest` too.

## How to see it

Read the plugin's `.github/workflows/ci.yml`.
