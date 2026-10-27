# B-0285: The QR scanner opens but its camera view stays black

Domain: app-ui, platform
Kind: defect
Weight: blocks a release
Found: 2026-10-27, the person on d3c7fce1 (build of 3f452acd)
Related: B-0024
Milestone: B-0070 (M4)

## What happens

The scan control opens the camera card and the status bar shows the camera in use, but the view is a
black square with no picture; nothing is decoded.

## What should happen

The live preview shows in the card and a QR code held up to it is read. The cause is found on the phone
(CameraX's preview surface, the texture the presentation layer builds from the scanner's controller
since c7a8d641, the image stream format the decoder asks for).

## Done

ef72aa61: `CameraPreview` sizes itself by its own aspect ratio and needs a finite box, and the
`FittedBox(cover)` around it handed it unbounded constraints, so the feed collapsed to nothing; the box
now takes the sensor's preview size in the preview's orientation. The camera itself was streaming all
along. Walked on d3c7fce1: the feed draws, leaving the scanner releases the camera (`dumpsys
media.camera`), «Доступ к камере выключен» after a revoke and back after a grant. A code read off the
camera live is not yet walked: the phone could not be aimed at a screen.

## Cost

One builder, shared with B-0287's phone walk (~190k tokens, 17 min).
