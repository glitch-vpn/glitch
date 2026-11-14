# B-0442: The simple shell's connect and server buttons jump when the servers drawer opens

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-14, the person's walk of the desktop app (M9, B-0401)
Related: B-0401

## What happens

In the simple desktop shell, opening the servers drawer moves the mascot connect button and the server button to the left in a jerk rather than smoothly.

## What should happen

They slide to their place with the drawer's own motion.

## How to see it

Windows, simple shell: open the servers drawer.

## Evidence

The person's report, 2026-11-14.

## Notes

## Done

f1b67233: the simple shell's body follows the drawer's progress, so the connect and server buttons slide with it. Walked on the M9 walk at d653cd77 (phone and Windows, 2026-11-14) with animations slowed tenfold, frame by frame.
