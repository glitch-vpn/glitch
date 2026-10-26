# B-0244: A disconnect's safety timeout closes the next session's tunnel on Android

Domain: vpn
Kind: defect
Weight: blocks a release
Found: 2026-10-26, the TUN walk on core 6e53a1f with plugin v0.2.0 (`GlitchVpnService.kt`)
Related: B-0229, B-0234
Milestone: B-0068 (M2)
Lands in: glitch_vpn_core_plugin, then this app

## What happens

Connect, disconnect, and connect again within 15 s: 15 s after the disconnect the log prints «Safety
timeout: forcing finalize after ACTION_DISCONNECTING» and «PFD closed by finalize» in the middle of the
new session. Traffic survives (the engine holds its own dup of the TUN fd), but the service is left
inconsistent: the user's next disconnect is ignored on the service side (its `finalized` flag is
already set, no ACTION_DISCONNECTING), and the service stays alive with its notification showing while
no VPN is up, until the next connect.

## What should happen

A disconnect's timeout belongs to that session and dies with it: a new session never sees an old
session's finalize.

## How to see it

The plugin's example app on the phone, TUN mode, xray: connect, disconnect, connect again within 15 s,
wait 15 s; then disconnect and watch the service. Reproduced twice (12:31:09 and 12:33:00 on
2026-10-26).

## Notes

`finalizeIfStuck` posts a 15 s callback that checks the per-instance `disconnecting` flag against the
companion-object `finalized` flag. `handleActionFinalize` never clears `disconnecting`, and the next
session's start resets the shared `finalized` to false, so the old instance's callback passes its
check and closes the new session's fd. A session id captured by the callback, or removing the callback
on finalize, closes it.

## Done

plugin 0474114: a `SessionGeneration` counter begun by every start and ended by finalize; the disconnect safety timeout and the system-start no-tunnel stop act only for the session that posted them, finalize removes the pending timeout and clears `disconnecting`. Walked on the phone: connect, disconnect, connect within 4 s, no safety timeout in the new session, the second disconnect stops the service and its notification. The app follows with the plugin tag of B-0243.
