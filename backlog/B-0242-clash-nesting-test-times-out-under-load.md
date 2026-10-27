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

## Done

A Clash document with a line indented past `clashMaxIndentation` (1000 columns) is refused before it
is read, so the quadratic cost of deep block mappings is bounded by input, not by a clock; the test
asserts the bound and the refusals, no wall-clock limit. 27 runs in a row and `test/data` under a
parallel golden run, green.
