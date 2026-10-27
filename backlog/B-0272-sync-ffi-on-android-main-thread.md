# B-0272: Synchronous core calls run on Android's main thread

Domain: vpn, platform
Kind: debt
Weight: gets in the way
Found: 2026-10-27, B-0270
Related: B-0270
Milestone: B-0068 (M2)
Lands in: glitch_vpn_core_plugin

## What happens

On Flutter 3.44 the root isolate runs on Android's main thread. The plugin's `engineStop`, `activeEngine`
and `isRunning` are synchronous FFI calls, so `activeEngine` and `isRunning` wait out an in-flight start
on the main thread (0.1–0.2 s observed once B-0270's fix is in).

## What should happen

No synchronous core call that can wait on a start or a stop runs on the root isolate: such calls go
through `Isolate.run` (as the pick and the ping do) or read a state the core publishes without a lock.

## Done

Core v0.2.3 (d8b56d1) answers which engine runs without its lock; plugin v0.2.3 (b8fb208) starts the
engine through `Isolate.run`.
