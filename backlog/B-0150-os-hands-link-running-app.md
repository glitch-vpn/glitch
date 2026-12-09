# B-0150: The OS hands a link to the running app

Domain: platform
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0022
Milestone: B-0075 (M11)
Depends on: nothing
Size: M

## What happens

Nothing reads the launch value of a `glitchvpn://` link.

## What should happen

Android delivers the intent (`app_links` or a channel of our own, after a licence check); on Windows the
runner forwards activation arguments to the single instance, ported from history. Walked cold and warm
on both platforms.

## Evidence

2026-10-21, B-0022's builder: `afterDeepLinkScheme` treats a bare `://…` as any link, so `routing/add` is accepted with no scheme or with `happ://`, `incy://` and `glitch://`. The OS listener filters by scheme itself (`glitchvpn://` only; `happ://` and `incy://` stay paste-only) and calls `routingProfileFromLink` before `readImportedLink`.

## Card
Goal: A `glitchvpn://` link opened from another app or the browser reaches Glitch VPN — started cold or
already running — and lands in the add stepper exactly as if it had been pasted.
Out of scope: the confirmation sheet and the routing-link drawer (B-0114, B-0198: not on the pages
yet; until then the stepper is the place a link is read, as for a paste); the QR scanner (B-0024).
Domains: platform — Android delivers the launch and the new-intent link (the manifest already declares
the `glitchvpn` scheme, AndroidManifest.xml:51); Windows: the runner's single-instance mutex
(`windows/runner/main.cpp:21-30`) forwards the second instance's argument to the running window
(WM_COPYDATA) instead of dropping it, and the first instance reads its own argument; the Inno installer
registers the scheme for the install's scope (`installer/inno/glitch_vpn.iss:96-100` writes HKCU while
the app installs for everyone — use HKA, and do the same in `installer/wix/Product.wxs.template`).
app-ui — one listener reads the delivered value, keeps only `glitchvpn://` (`happ://`, `incy://` stay
paste-only; `afterDeepLinkScheme` in `lib/data/sources/deep_link_schemes.dart` accepts more, so the
listener filters first), and opens the add stepper with the field filled; a `routing/add` link goes
through `routingProfileFromLink` (`lib/data/sources/routing_delivery.dart`) as a paste of it does.
Contract: none.
Design: the add stepper as merged (B-0112); nothing new is drawn.
Copy: none.
Flows: `dart run tool/areas.dart --files <changed files>` names them.
Done when: a new dependency's licence checked (MPL-2.0 compatible) or a channel of our own; `flutter
analyze` clean; the area tests green with a test for the scheme filter and for the delivery reaching the
stepper; walked on the phone (`adb shell am start -a android.intent.action.VIEW -d 'glitchvpn://…'`
with a made-up link, cold and warm) and on Windows (`start glitchvpn://…` against a debug build with
the scheme registered for the test, cold and warm); a debug build installs as `app.glitch.vpn.debug`.
Base: oss at a3f5a68

## Done

2202df6, cf661a1: one channel of our own (`app.glitch.vpn/links`) on Android (`MainActivity`, launch and new intent) and Windows (the first instance reads its argument, a second sends it by WM_COPYDATA, bounded to 64 KiB); `OsLinkListener` keeps `glitchvpn://` only and opens or fills the one add stepper through `showAddConfig`; the installers register the scheme for every user (HKA, HKMU). Walked on the phone cold and warm, and on Windows cold and warm with the stepper open; Windows warm with it closed and an elevated window were not walked.
