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
`_OutlinedDog`'s ring) — read better (the person: "it is better this way"). Both go, on every shell, the pages first. The TV's
focus mark is `VisorFocusRing` round the visor and stays. With no dilated stroke left, `BakedSvg`'s
`grow` and its dilate go too, if nothing else uses them.

## Card

Goal: The mascot draws without its two outside strokes, on every shell, as the person chose.
Out of scope: the TV's focus mark (`VisorFocusRing`), the visor's coloured frame and its frame cycle,
the dog's fill, the stick's whole-page raster (B-0578).
Domains: app-ui — `lib/core/ui/connect_button.dart` loses the visor's outside stroke
(`headsetOutlineAsset` in `palette.frameStroke` with `grow`) and `_OutlinedDog`'s ring, with what only
they used (`outline`, `ringWidth`, `ring`, `frameStroke`, `mascotRing`); `lib/core/ui/baked_svg.dart`
loses `grow`, its dilate and its padding if nothing else uses them; design — the mascot on the pages
(F4's replica `design/cross-platform/system/F4-connect-button.jsx`, K9, the UI-kit's F4) loses the same
two strokes.
Contract: none.
Design: F4, K9; the pages change in the same task.
Copy: none.
Flows: AF-01/shells; seen on the stick and the phone.
Done when: `flutter analyze` clean; `dart run tool/areas.dart --check`; the whole suite with every golden
the mascot moves redrawn and looked at by sampling each suite; the design's renders of F4 and K9
without the strokes.
Base: oss at ce9a4dba.

## Done

c065426f (the app draws the dog and the visor without outside strokes; `BakedSvg` lost `grow` and its
dilate), bc545578 (196 goldens, every changed pixel inside the mascot's box), 00b2c8e3 (the pages:
F4's replica, the UI-kit's F4 and its specimens, the K32 rules, the digest; `--mascot-connected-ring`
gone). The whole suite passed (7015). Seen by the person on the stick and the phone in the experiment
build; the merged build not yet installed on them. Open: the extension's pages (`Extension New`, `Old`,
the store banners, the promo video) still draw the strokes, and the kit's F4 is labelled as the
extension's mascot — whether the extension follows is the person's.

## Cost

| Agent | Model, effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|
| domain-dev, the experiment on the devices | Sonnet, own | 132k | 63 | 12 | — |
| fullstack, the code | Sonnet, own | 128k | 54 | 24 | — |
| designer, the pages | Opus, own | 181k | 90 | 47 | — |

## The extension follows, 2026-11-26 (the person)

Yes, remove them: the extension's pages lose the same two strokes — `Extension New.dc.html` (with its own
`--mascot-connected-ring`), `Extension Store Banners.dc.html` and `promo-video.jsx`. `Extension Old` is
the archived earlier design and stays as it was drawn.
