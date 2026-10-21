# B-0083: Every claim on `deep-links.md` and `devices.md` has a conformance test

Domain: data
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0067 (M1)
Depends on: B-0022
Size: S

## What happens

Neither page has a conformance suite.

## What should happen

A test per claim: the three link forms, no control links, the HWID's rules.

## Done

f2c83e4, ab7c371: every claim of the page has a test in test/conformance/ or a stated reason (UI, the core, advice); divergences are skipped under the card that fixes each (B-0025, B-0199, B-0230 to B-0233). Tests only; merged without a separate review.
