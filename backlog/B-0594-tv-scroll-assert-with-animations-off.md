# B-0594: With the system's animations off, the TV's arrow scrolling stops on a debug assertion

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-30, the QA walk of B-0591 on the Mi TV Stick, `lib/core/ui/tv_focus.dart:138`
Related: B-0591, B-0469

## What happens

`tvScrollOnArrows` scrolls a long TV block by half a viewport on ↑ and ↓. When the system's animations
are off (`MediaQuery.disableAnimationsOf`), it calls `animateTo` with `Duration.zero`, which a debug
build refuses: the block does not move, and the log shows an unhandled assertion. A release build skips
the assertion and jumps, so a user is probably not affected; a walk with animations off, as the
`android-device` skill sets them, is.

## What should happen

With animations off the block jumps to the target (`jumpTo`); with them on it animates as now.

## How to see it

On the stick, `adb shell settings put global transition_animation_scale 0`, open a server link with a
long path (`am start` a made-up `glitchvpn://import/…`), and press ↓ on TV86's Server block; set the
scale back to 1 after.

## Evidence

```
Unhandled Exception: … scroll_activity.dart: Failed assertion: line 705 pos 15: 'duration > Duration.zero'
```

## Notes

The zero duration came in with aee40d2b. Callers: TV86's Server block (`tv_add_config.dart`), the
licences screen (TV41) and `tv_share_server.dart`.
