# B-0235: A tun2socks start that fails, or a stop that races it, kills the whole process

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the review of core 7ae31b8 for B-0234, `internal/core/tun2socks_bridge.go:95-120`
Related: B-0234, B-0226
Milestone: B-0068 (M2)
Lands in: libglitchcore

## What happens

The tun2socks bridge runs `engine.Start` on a goroutine, and the fork's `engine.Start` reports a
failure with `log.Fatalf` (fork v2.7.1, `engine/engine.go:46-49`), which ends the host process: the app
on Android, the service on Windows. Two paths reach it:

- the engine fails to start (a TUN it cannot open, a proxy URL it refuses);
- a stop takes `_engineMu` before the goroutine's `start()` does and clears the key, so `start()` runs
  with an empty key and fails — a connect followed at once by a disconnect. The dup handed to it is
  then never wrapped and stays open.

## What should happen

A tun2socks start failure is an `EngineError` like any other engine's, the process lives on, and the
duplicated TUN fd is closed; a stop before the start is a clean no-op.

## How to see it

Not reproduced live. Read off the fork's source and the bridge; a test that stops the bridge before
its goroutine starts should show it.

## Notes

On non-Windows nothing returns an error synchronously after the dup, so B-0234's deferred close does
not apply here as written; the fix is to call the fork's non-fatal start path (or recover the error
before `Fatalf`) and to hold the key under the same lock as the start.

## Done

core 384818f with fork glitch-vpn/tun2socks v2.7.2 (upstream #552 plus 1621a64): `engine.Start` returns its error instead of exiting, owns the fd:// descriptor from the call on (closes it when it fails before opening the device), and a failed start tears down what it built; the bridge starts tun2socks synchronously and returns the failure as the engine start error. Walked on the phone: xray and mihomo TUN, three quick connect/disconnect cycles each, same process throughout. A failing start was not provoked live (the example has no control for it); the unit test covers it.
