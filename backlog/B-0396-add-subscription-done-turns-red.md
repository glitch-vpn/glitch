# B-0396: Done on the add-subscription stepper's last step turns a brand-red fill

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-13, the person, on the desktop
Related: B-0397
Milestone: B-0401 (M9)

## What happens

On the last step of adding a subscription (the stepper's `added` step, AS6), the Done button takes a
brand-red background. The person has not seen such a button in the kit: «какой-то brand-red фон
становится, у нас такой кнопки по киту не видел».

## What should happen

Done is drawn as the kit's button the AS6 frame names, in each of its interactive states, and nothing
else.

## How to see it

Desktop: add a subscription and reach the last step; look at Done at rest, under the pointer, focused and
pressed.

## Evidence

`lib/features/home/presentation/add_config_stepper.dart` (≈:425): the `added` step's action is
`GlitchButton.secondary(label: translations.done, icon: check, block: true)`. Goldens
`test/golden/goldens/add_stepper_as6_{dark,light}.png` draw it at rest only.

## Notes

Not reproduced yet. The rest state in the golden is the kit's; suspect an interaction state (focus taken by
the button when the step appears, or hover) that the secondary button paints with a colour the kit does not
give it. Compare with the AS6 frame and the kit's F-button states before changing anything.

## Done

3568635c. Every secondary button, not Done alone: its four-colour hover outline was four offset shadows
behind the box, and while the fill faded in over 200 ms they showed through it as a magenta block. The
outline is now painted only past the box's edge and fades on its own (`GlitchButtonLook.outline`).
