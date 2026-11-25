# B-0579: Try a plain power button in place of the mascot on a weak TV

Domain: app-ui, design
Kind: idea
Weight: gets in the way
Found: 2026-11-25, the person, after B-0578's measurement on the Mi TV Stick
Related: B-0578, B-0575, B-0469

## What happens

On the TV, Connect is the mascot (K32, K33), and with the focus on it the visor's frame cycle asks for a
frame every vsync. On the Mi TV Stick each of those frames costs a whole-page raster of about 33 ms
(B-0578), so the cycle plays at half rate and a key press waits behind it.

## What should happen

Try the concept other VPN apps use on the TV: a plain icon button with the power glyph as Connect, in
place of the animated mascot. The person, 2026-11-25: decide from the device's own resources and frame
rate, not for every TV — a device that keeps up keeps the mascot.

The TV's wordmark goes with it. B-0575 stopped it on every TV; the person, 2026-11-25: that was a
mistake, since its own drawing is not the cost (B-0578). It runs again on every TV until this card
decides where it stands still (on the devices that get the power button). Not done yet: undo the
wordmark's part of 975ade5e (`<LogoText still />` in K32, the `still` option in `kit-shell.jsx`), let
`lib/app/shell/tv_lead_head.dart`'s `GlitchAnimator` run, and change `tv_home_idle_test.dart` to match.

## How to see it

Home on the Mi TV Stick (serial 26919800005961273), focus on Connect; compare with the phone or a faster
Android TV.

## Notes

To settle in the design first: the power button's frames and states on K33 (idle, focused, connecting,
connected), and what measure of the device picks it — RAM and the ABI known at start, or the frame
times the app measures while running, and whether a choice made once is kept. B-0578's routes may make
the stick fast enough that this is not needed.
