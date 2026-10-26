# B-0242: The deep Clash nesting test fails under load on a wall-clock limit

Domain: data
Kind: debt
Weight: gets in the way
Found: 2026-10-26, the build of B-0184; `test/data/sources/subscription_body_test.dart`, «clash nesting refuses indented mappings deep enough to overflow as malformed»
Related: none

## What happens

The test asserts the parse finishes in under 5 s and failed once at 5.13 s while other suites ran in
parallel; it passed on rerun.

## What should happen

The test proves the parser refuses the input without walking it all — by a bound it can count (depth
reached, nodes visited) rather than by the machine's speed.
