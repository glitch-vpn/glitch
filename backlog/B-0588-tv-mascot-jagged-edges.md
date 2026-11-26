# B-0588: The mascot's edges look pixelated on the TV

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-26, the person, on the Mi TV Stick and a ~16" low-resolution TV
Related: B-0469, B-0548

## What happens

On the TV the mascot's edges look stepped, as if the art were a scaled raster. The stick renders
1280×720 at 213 dpi (a device pixel ratio of about 1.33), and a small, low-resolution TV then scales
that picture to its panel.

`BakedSvg` (`lib/core/ui/baked_svg.dart`) cuts the dog, the visor's parts and their outside strokes
into an image once per size, colour and pixel ratio, and draws it with `FilterQuality.none`. The
outside strokes (`grow`) come from `ImageFilter.dilate` on that raster, whose square kernel steps an
antialiased edge by whole device pixels. At the phone's ratio (about 2.75) the steps are too small to
see; at the stick's 1.33 they are a third of a dp each, and the TV's own scaling makes them larger.

## What should happen

The mascot's edges are as smooth on the TV as the vector art, at no frame cost (B-0578: every frame on
the stick costs a whole-page raster; the bake exists to keep the mascot cheap).

## How to see it

Home on the stick, the mascot; a Marionette screenshot of the visor's outline, enlarged, against the
same crop of the phone.

## Notes

Suspected, not measured: the dilated outside strokes. Ways to try, measured on the stick: bake at twice
the pixel ratio and draw with `FilterQuality.medium` (supersampled, a larger image); or draw the outside
stroke as a vector stroke in the bake instead of a dilate. The TV's own scaling of the stick's 720p
signal is outside the app.

## Decided, 2026-11-26 (the person)

On the stick and the phone side by side, the mascot without both outside strokes — the visor frame's
dark stroke (`palette.frameStroke`) and the grey contour round the dog (`palette.mascotRing`,
`_OutlinedDog`'s ring) — read better: «так лучше». Both go, on every shell, the pages first. The TV's
focus mark is `VisorFocusRing` round the visor and stays. With no dilated stroke left, `BakedSvg`'s
`grow` and its dilate go too, if nothing else uses them.
