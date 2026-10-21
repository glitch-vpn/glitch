# B-0233: A geo file behind a redirect is downloaded whole on every check

Domain: data
Kind: defect
Weight: gets in the way
Found: 2026-10-21, the conformance suites of routing.md and geo.md
Related: B-0081, B-0082
Milestone: B-0067 (M1)
Size: S

## What happens

`GeoTransport` sends validators only to the first address, so a file behind GitHub's `/latest/`
redirect is downloaded in full each time; geo.md says the redirect plus GitHub's ETag are enough.

## What should happen

The validators are sent on the redirected request, so an unchanged file costs no download.

## Done

d055d5b: the stored ETag and Last-Modified go on every hop, so an unchanged file behind a redirect costs no download.
