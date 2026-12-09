# B-0080: Every claim on `subscription.md` has a conformance test

Domain: data
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0067 (M1)
Depends on: nothing
Size: M

## What happens

Only `responses.md` has a suite in `test/conformance/`; `subscription.md` has none.

## What should happen

Each row and sentence of `subscription.md` has a test, or a filed reason why not.

## Card
Goal: Every row and sentence of the published `subscription.md` is held by a test in
`test/conformance/`, or by a filed reason why it cannot be.
Out of scope: Fixing a divergence the tests find: each one is reported with its failing test and
filed by the coordinator, and the test is skipped with the card's id rather than softened.
`responses.md` already has its suite.
Domains: data (tests only, `test/conformance/`).
Contract: none.
Design: none.
Copy: none.
Flows: UC-06, UC-07.
Done when: a claim-by-claim table in the report (claim, test name or reason); `flutter test
test/conformance` green with the divergences skipped by id; `flutter analyze` clean.
Base: oss at the commit that added this section.

## Done

5af01a2, 11ed144. `test/conformance/subscription_page_conformance_test.dart` holds the page claim by
claim; both suites share `test/support/subscription_harness.dart`. 113 pass and 11 are skipped, and
`--run-skipped` fails exactly those 11: B-0203 (five), B-0204, B-0025 (38k and 38l), B-0023 (two),
B-0059. The awg-pin claim waits on the page's correction (B-0207). A first round passed tests that
held the parser or an unreachable path rather than the page; the review caught them.

## Cost

fullstack (Opus, medium): 238k tokens, 133 tool calls, 30 min over three rounds. domain-reviewer
(Opus, high): 132k tokens, 48 calls, 6 min, one blocking finding.
