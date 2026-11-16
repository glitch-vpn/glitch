# B-0477: The pages draw the app on a tablet

Domain: design
Kind: idea
Weight: gets in the way
Found: 2026-11-16, the person
Related: B-0469, B-0478

## What happens

An Android tablet gets the phone shell stretched: `shell_mode_provider.dart` returns `ShellMode.mobile`
for every platform without a desktop window.

## What should happen

The pages draw a tablet layout. Wide in landscape (about 840 dp and up), it takes the TV Home's frame:
one page, with the mascot and status on the left, the provider shelf on the right and the open
provider's servers under it (flow T, K33). It runs at touch density: the phone's tokens, 48 dp targets,
no focus rings, a tap where TV has focus, and a swipe on the shelf. In portrait a tablet keeps the phone
shell. Settings, Info and the sheets follow from it: the designer says which phone frames carry over as
they are and which need a tablet variant.

## Notes

The person, 2026-11-16: «заведи под планшет дизайн и карточки под реализацию». Drawn by the `designer`
after the TV's open points, as its own flow on the Cross-platform page.
