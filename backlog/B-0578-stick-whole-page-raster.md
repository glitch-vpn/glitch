# B-0578: Every frame on the TV stick costs a whole-page raster of about 33 ms

Domain: app-ui, platform
Kind: defect
Weight: gets in the way
Found: 2026-11-25, the measurement of the focused mascot's frame cycle on the Mi TV Stick, oss at ee227359
Related: B-0575, B-0576, B-0567, B-0536, B-0298, B-0469, B-0579

## What happens

On the Mi TV Stick (Mali-450, OpenGL ES 2.0, Impeller GLES) every frame the app draws costs a raster of
the whole 1280x720 page, whatever changed in it. With the focus on the idle mascot on Home, the visor's
frame cycle asks for a frame each vsync and the stick rasterises 30 frames a second at 33.2 ms each, so
the cycle plays at half rate and a key press waits behind it. A plain focus step costs the same
whole-page raster.

The cycle is `_frameCycle` in `lib/core/ui/connect_button.dart`: `_CyclingFrame` stacks five
`Opacity(BakedSvg)` layers of the visor's outline under an `AnimatedBuilder`. `GlitchAnimator` runs only
for the connected mascot, the top bar's wordmark and `tv_lead_head`.

## What should happen

A frame in which only the mascot's visor changes costs the stick little more than drawing the visor, so
the cycle plays at full rate and a key press is answered within a frame or two. The cycle keeps
playing: the person refused to stop or shorten it (q21, 2026-11-24).

## How to see it

Profile build for armeabi-v7a with `applicationId` `io.github.glitchvpn.debug` (a profile build installs
over the debug app and its data only under that id; an `applicationIdSuffix` on the release type does
not reach Flutter's profile type), `adb install -r` on serial 26919800005961273, Home with servers, focus
on the mascot, 7 s of timeline, `GPURasterizer::Draw` spans read as in B-0575.

## Evidence

| | BeginFrame/s | raster draws/s | raster per draw | saveLayer/s | UI per BeginFrame |
|---|---|---|---|---|---|
| oss as is | 60 | 30 | 33.2 ms | 30 | 0.4 to 1.8 ms |
| cycle isolated, no saveLayer | 60 | 30 | 33.2 ms | 0 | 0.2 to 1.0 ms |

- The raster thread is the cost: about 27 of the 33 ms in `ReactorGLES::Operation` /
  `RenderPassGLES::EncodeCommandsInReactor`. The UI thread is under 2 ms.
- The cycle's own drawing does not move it: five layers cut to two, every `saveLayer` removed (30/s to
  0), each layer drawn as an alpha `drawImage` in its own `RepaintBoundary` driven by a repaint
  listenable (no rebuild, no page repaint), and the nav pill's blur shadow removed — 33.2 ms each time.
- A page without the cycle, one tile's name sliding: about 10 ms a frame, from a debug build, so
  indicative only.
- The isolated cycle is kept as a patch outside the repository; it lowers the UI thread's work and
  removes the `saveLayer`s with no raster gain.

## Notes

Suspected, not tested: Impeller GLES on the Mali-450 does not keep a `RepaintBoundary`'s layer as a
texture, so the engine re-encodes the whole page every frame and the cycle only triggers it. The flat
33.2 ms (exactly two vsyncs) may also be a swap that blocks rather than GPU work that long; untested.

Ruled out: pre-rendering the cycle's frames. Drawing the cycle is already cheap, and 180 frames at about
300x150 px would hold about 32 MB on a 1 GB device.

Routes, in the order they would be tried:

1. Find which element of the Home page is expensive on this GPU (blurs, gradients, the fades, clipped
   layers, the banner image) by removing them one at a time under the same timeline. A gain there helps
   every key press, not only the mascot.
2. Whether this Flutter still lets an app on a GLES 2.0 device run without Impeller, and what the raster
   costs then.
3. Freeze the page behind the mascot into one image while the cycle plays
   (`RenderRepaintBoundary.toImageSync`) and draw that plus the visor: an architectural change to the TV
   shell.

The measurement left a throwaway profile install, `io.github.glitchvpn` (no data), on the stick.

The person, 2026-11-25: not now; the card waits in Later.

## Taken into work, 2026-11-30

The person, on the Reduce motion power button (B-0579): a stepped comet at 10 frames a second reads
cheap, and a simple spinner must run on this stick without holding the interface back. The comet turns
smoothly, so on the stick it runs at what a 33 ms frame allows until this card lands; the work starts
now, beside B-0579's power button.

## Done

Not reproduced at b508fd07 (2026-11-30, a profile build on the stick, Impeller GLES, VM timeline
polled for 8 to 24 s per case). Home with servers and the mascot's frame cycle playing ran at 60 fps
with a raster of 16.5 ms, one vsync; the 33.2 ms of 2026-11-25 did not come back, and why it was
there then is not known. A spinner turning on that page kept 60 fps, and a D-pad press waited 32 to
56 ms with it turning or still alike.

- What does cost frames: the live connected mascot (53 fps, 44 with a spinner), which Reduce motion's
  power button replaces (58.7 to 60 fps in the same runs); and a comet drawn as a stack of alpha arcs,
  whose copies break 60 fps from about eight. One arc with a sweep-gradient shader, or a pre-rendered
  image turned, held 60 fps with sixteen copies; B-0579's comet is the former.
- No single element of Home is expensive: with the GPU loaded, removing any one moved the raster by
  1.8 ms at most. The held wordmark draws about four `saveLayer`s whenever the page repaints (B-0596).
- Skia (`--enable-impeller false`) still runs in Flutter 3.44, about 25 % cheaper under load, but the
  engine logs the opt-out as deprecated and going away; whether to use it is the person's call.
- Freezing the page into one image (route 3) is not needed for one comet.

## Cost

One investigator run of about 55 minutes and 124 tool calls on the stick, with a 772-line throwaway
prototype kept outside the repository; no code changed.
