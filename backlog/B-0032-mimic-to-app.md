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

## Card, 2026-11-06
Goal: Offer the existing Glitch VPN, Fast Weather and Easy Cam identities from the design as working Android launcher names and icons. The person confirms the feature is needed.
Out of scope: Windows identity changes and new identities.
Domains: platform (launcher aliases and method channel), app-ui (the existing identity selector), design (existing artwork).
Contract: platform reports and safely changes the enabled launcher identity.
Design: K14 MimicRow and design/assets/images/mimic/*.svg.
Copy: existing identity names and reviewed disguise label in six locales.
Flows: settings interface and Android launcher, from areas.
Done when: existing configs survive install/update and identity changes; one launcher entry remains; each identity launches the app; code and platform tests, analyze and golden checks pass; device walk performed.
Base: oss at 90ca1e30.

## Verified, 2026-11-06
The complete suite passed: 3828 tests, one skipped. Flutter analysis and the areas check passed. Changed screenshots were opened in both themes. On d3c7fce1, the new subscription imported nine servers and connected; notification drawer opened and closed; each launcher identity had one enabled entry, launched the app, and Easy Cam persisted after a cold restart. The original Glitch identity was restored.
