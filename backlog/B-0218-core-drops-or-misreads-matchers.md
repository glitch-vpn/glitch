# B-0218: The core drops an invalid geo code and misreads a keyword that looks like another matcher

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-21, core lane A
Related: B-0088
Milestone: B-0068 (M2)
Size: S
Lands in: libglitchcore

## What happens

An invalid `geoip:` or `geosite:` code (non-ASCII, or holding a comma) is dropped silently rather than
refused (`internal/mihomoconfig/mihomoconfig.go:276-283`, `internal/xrayconfig/routing.go:66-72`).
xray passes a `keyword:` value through bare (`internal/xrayconfig/routing.go:78`), so `keyword:domain:x`
reads as a `domain:` matcher. Read in the code, not tested.

## What should happen

`routing.Profile.Validate` refuses both, as it refuses a comma that splits a rule line.

2026-10-26: core d44dbbd (branch, not yet tagged) refuses these at validation; the app refuses a keyword
that reads as another matcher in `isWellFormedMatcher` and drops a stored one at session assembly
(644e769), so the tag breaks no connect. Closes with the core tag.

2026-10-26: on libglitchcore main (2fe0446, eef5a54, 8e10f7d), three security reviews; released with the next core tag.

## Done

Released in core v0.2.3, plugin v0.2.3, pinned by the app.
