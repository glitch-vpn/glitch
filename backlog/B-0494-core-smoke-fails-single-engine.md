# B-0494: The core's smoke suite fails when one engine is built out

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-17, B-0246's core run, `libglitchcore/internal/smoke`
Related: B-0246

## What happens
The smoke suite (`internal/smoke`, tag `integration`) fails in the `no_xray` and `no_mihomo`
compositions, on v0.2.22 as on v0.2.23. CI's composition jobs test without the `integration` tag, so it
runs only through `make test` in the container, where it passes with both engines; a single-engine build
ships with its end-to-end paths untested.

## What should happen
Each composition runs the smoke tests its engines can pass, in `make test` and in CI, and skips the
rest by build tag.

## How to see it
In the core: `make test ENGINES=xray`, then `ENGINES=mihomo` (the container's `GLITCH_ENGINES`).

## Notes
The smoke files carry `//go:build integration` and nothing for the engine, so a test that needs xray
still builds without it; that is the suspect, not checked. Read the failures first.
