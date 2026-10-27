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
