# B-0081: Every claim on `routing.md` has a conformance test

Domain: data, vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0067 (M1)
Depends on: B-0025, B-0026
Size: M

## What happens

`routing.md` has no conformance suite.

## What should happen

A test per claim: precedence, the address rules, the profile's three shapes.

## Done

dc87e53: every claim of the page has a test in test/conformance/ or a stated reason (UI, the core, advice); divergences are skipped under the card that fixes each (B-0025, B-0199, B-0230 to B-0233). Tests only; merged without a separate review.
