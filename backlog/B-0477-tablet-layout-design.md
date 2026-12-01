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

## Design drawn, 2026-11-16

Flow B «Планшет», frames TB1–TB17, and card K36 (`kit-tablet.jsx`, `screens-tablet.jsx`), by the designer
in 1f083326 and 4b1b067f.
- The tablet layout takes a window at least 840 wide and 480 high. A phone on its side, portrait and a
  split screen keep the phone shell, with portrait in a centred column of at most 500.
- It runs at phone density with 48 dp targets and no focus rings. TV's Home parts take a density prop.
- The F5 pill sits at the top of the main column, and Add, QR and the bell at the band's end.
- Each server row has ★ and ping icon-buttons; a long press opens the F18 menu, and the provider ⋮ sits
  in the head.
- Settings is list and detail; Info puts the K22 card left and the logs right.
- Every sheet becomes the F12 drawer at touch size in landscape.
Not drawn: the Routing Inspector tab, the notification centre and a record's details, which follow K36's
rules. K30's drawer takes touch size in code (B-0478). Waiting on the person's review.

## The person, 2026-12-01

Approved as drawn (q41): flow B, TB1–TB17 and K36, with TB20–TB23 for Reduce motion. B-0478 builds it.

## Done

Approved 2026-12-01 and built by B-0478; TB24 and TB25 (the Inspector tab) added 2df9bb42, the section
order made the TV's in da1f9a5e.

## Cost

Three design runs.
