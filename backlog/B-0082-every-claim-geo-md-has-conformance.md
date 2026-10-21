# B-0082: Every claim on `geo.md` has a conformance test

Domain: data, vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0067 (M1)
Depends on: B-0025 (38j)
Size: M

## What happens

`geo.md` has no conformance suite.

## What should happen

A test per claim: sharing by URL and by content, the 40 MB refusal, the `.sha256` revalidation, the `cn`
list.

## Done

6ef3872: every claim of the page has a test in test/conformance/ or a stated reason (UI, the core, advice); divergences are skipped under the card that fixes each (B-0025, B-0199, B-0230 to B-0233). Tests only; merged without a separate review.
