# B-0255: Auto across all providers leaves out the links its engine cannot carry without saying so

Domain: app-ui, copy
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the build of B-0250
Related: B-0250

## What happens

Under Auto across all providers the connect keeps one engine for the whole pool and leaves out the
links that engine cannot carry (`HomeState.leftOut`); nothing on screen says how many were left out or
which.

## What should happen

The pages draw where a pool's left-out links are named (a line under the Auto row or the status, with
the count, and the links by name on demand), the copywriter writes it in six locales, and the home
shows it.
