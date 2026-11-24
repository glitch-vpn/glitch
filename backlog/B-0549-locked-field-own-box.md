# B-0549: LockedField draws its own field box beside GlitchFieldBox

Domain: app-ui
Kind: debt
Weight: cosmetic
Found: 2026-11-24, the style review of B-0473's lazy K31 preview
Related: B-0473

## What happens

`GlitchFieldBox` (`lib/core/ui/glitch_field_box.dart`) is F2's field box: a fill and a ring of
`roundControl`, `regularHeight` at least, a ring that animates on the state motion, and the keyboard
focus ring. `GlitchField` and K31's `GlitchRecordPreview` stand on it. `LockedField`
(`lib/features/settings/presentation/applies_to.dart`, around line 49) still builds the same fill and
ring by hand in a `Container`.

## What should happen

`LockedField` stands on `GlitchFieldBox` too, so the field box is drawn in one place.

## How to see it

Read `applies_to.dart` beside `glitch_field_box.dart`.

## Notes

Moving it was tried in B-0473 and reverted. The `advanced_routing_*` goldens (mobile, dark and light)
moved by 93 px each, after an inset was added for the `Container` border's padding of its child, and by
972 px before. The remaining pixels are anti-aliased corners: `LockedField` paints its ring as a
decoration border under the content, while the box paints it as a foreground border. The fix either
accepts those pixels, after checking against F2's frame, or finds which of the two the frame draws and
makes both match it.
