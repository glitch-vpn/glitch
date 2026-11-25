# B-0573: The TV's focus ring in the overlay shows a frame late

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-11-25, the domain review of the TV fixes (B-0570)
Related: B-0570

## What happens

`TvFocusFrame` draws its ring in an overlay that measures its element only after the frame, and shows
or hides a frame late (`lib/core/ui/keyboard_focus.dart:217-238`). On the first frame after a D-pad
move no ring stands anywhere, and an element whose size changes with the focus gets a ring of the old
size for a frame. The pill, the only such element found, now draws `GlitchFocusRing.around` itself as a
named exception (`docs/code-style.md` §1.6).

## What should happen

The overlay ring takes its element's size and position during layout, so it is never a frame late,
and the pill's exception goes.

## Notes

Flutter 3.44.6 has `OverlayPortal.overlayChildLayoutBuilder` (`overlay.dart:1923`), which gives an
overlay child its anchor's geometry during layout: keep the overlay shown and draw the ring from the
focus flag.
