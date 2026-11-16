# B-0469: The app on Android TV

Domain: app-ui, platform, design
Kind: idea
Weight: gets in the way
Found: 2026-11-16, the person (a Xiaomi TV stick)
Related: B-0468

## What happens

The manifest declares no `LEANBACK_LAUNCHER` category and no TV banner, and it does not mark the touch
screen as optional, so Android TV's launcher does not list the app and Play does not offer it to a TV.
The screens are built for touch and pointer: nothing is laid out for D-pad focus, and no frame on the
pages draws a TV screen.

## What should happen

To be decided with the person and the design:
- whether TV is a target;
- which shell a TV gets (likely the phone shell at TV density, or a dedicated one);
- how focus moves through each screen with a D-pad.

Then the manifest entries, the banner, and focus order and visible focus on every screen.

## Notes

Many TV sticks run a 32-bit Android even on a 64-bit CPU, so TV depends on B-0468 too. The person's
Xiaomi TV stick can serve B-0468 as a 32-bit test device before any TV interface exists: the debug
build is installed and started over adb, and Marionette drives it by widget, not by D-pad.

## Decided, 2026-11-16

The person: TV is a target, without doubt. In their own VPN service about ten of sixty users asked for
Android TV support. It is in v1, as the milestone right after M10, ahead of B-0460 and M11 (the person). Left to decide
with the design: the shell and the focus model.

2026-11-16, the test device: a Xiaomi Mi TV Stick, Android TV 10, `leanback_only`, no touchscreen,
1280x720 at 213 dpi, 32-bit only, 1 GB of RAM.
