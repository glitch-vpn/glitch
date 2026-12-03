# B-0645: On macOS and Linux a hidden window would stop the subscriptions' refresh

Domain: data, platform
Kind: defect
Weight: gets in the way
Found: 2026-12-03, the B-0644 build, `lib/app/refresh_lifecycle.dart:21-22`
Related: B-0644, B-0189, B-0190

## What happens

`refresh_lifecycle.dart` stops the subscription scheduler on the lifecycle's `pause` and `hide`, which is
right on a phone, where the system unloads the interface. On macOS and Linux a window hidden to the tray or
minimised is reported `hidden`, so the app running in the tray would stop refreshing its subscriptions. On
Windows the embedder reports no `hidden` for either (B-0644), so it does not happen there today.

## What should happen

On a desktop the refresh runs while the app runs, seen or not; only the interface stops drawing (B-0644).
The phone keeps today's behaviour.

## How to see it

macOS or Linux, once they build: hide the window to the tray past a subscription's refresh time; no sweep
runs. On Windows: not reproducible.

## Notes

The rule since B-0644: nothing but drawing depends on the window being seen (`docs/map/platform.md`).
