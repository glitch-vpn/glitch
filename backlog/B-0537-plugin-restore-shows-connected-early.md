# B-0537: Restoring the UI during a connect shows «connected» before the engine is up

Domain: vpn
Kind: defect
Weight: cosmetic
Found: 2026-11-23, the review of B-0534 (read in the plugin v0.2.35, not run)
Related: B-0534

## What happens

The plugin's `initialize()` (`lib/glitch_vpn_core.dart:946-950` at v0.2.35) shows «connected» whenever
`activeEngine()` is non-empty, and the core counts a start still in flight there; so a UI restored during a
connect (the app reopened, the window shown) reads «connected» before the engine is up.

## What should happen

A restore during a connect reads «connecting» until the core reports Connected (after B-0534 the core's
replay reports Connected only for an engine that is up).

## How to see it

Reopen the app while a connect is still starting (a slow server), and read the status before it comes up.
