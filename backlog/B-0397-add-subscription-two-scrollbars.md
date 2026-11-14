# B-0397: The add-subscription stepper's last step shows two scrollbars

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-13, the person, on the desktop
Related: B-0396
Milestone: B-0401 (M9)

## What happens

On the last step of adding a subscription, scrolling down shows two scrollbars side by side («при скроле
вниз вижу два скролла»).

## What should happen

One scroller, one scrollbar: the F12 drawer's body scrolls and shows its thin bar (on hover, as the design's
`DrawerBody` does); nothing inside it scrolls on its own.

## How to see it

Desktop: add a subscription with enough servers that the last step overflows the drawer, then scroll down.

## Evidence

The drawer's scrollbar was moved into its side gutter in M8 (d4d2884a, `GlitchDrawer`), which would make a
second, inner scrollbar visible beside it where before they overlapped.

## Notes

Find which build the person saw it on before blaming d4d2884a. Suspect the stepper's step body keeps a
scroll view of its own inside the drawer's.

## Done

7bbb7f3b. The step held no scroller; the desktop's default scroll behaviour added a bar of its own to the
drawer's scroll view beside the one `GlitchDrawer` draws. The drawer's view opts out of the default bar.
