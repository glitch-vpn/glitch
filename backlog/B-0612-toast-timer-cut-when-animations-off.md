# B-0612: A toast leaves at once when the system turns animations off

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-01, the qa walk of B-0608 on the stick
Related: B-0608, B-0579

## What happens

A toast's countdown is an `AnimationController` with the default `AnimationBehavior.normal`
(`lib/core/ui/glitch_toast.dart`, `_countdown`). When the system disables animations (Android's
`transition_animation_scale` 0, or the accessibility switch), Flutter runs such a controller at 5% of
its duration, so a 3 s toast leaves in about 150 ms. Someone who turns animations off for comfort loses
every timed toast.

## What should happen

A toast stays for its full time whatever the system's animation setting; only its motion shortens.

## How to see it

`adb shell settings put global transition_animation_scale 0`, then any toast. Set it back to 1 after.

## Notes

The countdown is a timer, not motion: `AnimationBehavior.preserve`, as `glitch_toggle.dart` already
uses for its own controller. Check the other controllers that time something rather than move it.

## Done

A toast's countdown preserves its duration when the system turns animations off; the motion
controllers still shorten. A test holds it on the phone and the desktop, and `docs/code-style.md` §1.5
names the rule. The whole suite passed at the merge (7360 tests). Not walked on the stick with the
animation scale at 0.

## Cost

One fix run.
