# B-0032: Changing the app's name and icon on the device needs artwork the design has not drawn

Domain: platform, design, app-ui
Kind: decision
Weight: gets in the way
Found: 2026-09-04, the settings pass (`mimic-to-app`); on the pages in `design/cross-platform/kit-settings-interface.jsx`
Milestone: B-0072 (M6)
Size: M

## What happens

The settings carry `mimic-to-app`: it changes the app's name and launcher icon on the device to one of
several identities. The card is small; the rest is an `activity-alias` per identity in the manifest, a
channel to `PackageManager.setComponentEnabledSetting`, and launcher artwork per identity. The pages
draw each identity as a 32 preview, which is a picture of an icon rather than one.

## What should happen

Per identity, the design hands over five raster densities (48, 72, 96, 144, 192) and an adaptive pair
— a foreground and a background on a 108 dp canvas, of which the middle 72 dp is all a launcher's mask
is sure to keep — either as the vector at 108 dp with the two layers apart, or a flat square at 192 or
more plus a decision on the background. The densities can be generated; the adaptive split and the
safe-zone framing are drawing decisions. Whether it is v1, and how many identities, is the person's
call. The updated Glitch icon needs the same.
