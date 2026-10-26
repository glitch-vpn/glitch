# B-0270: Rapid connect and disconnect cycles freeze the Android app

Domain: vpn, platform
Kind: defect
Weight: blocks a release
Found: 2026-10-26, the person on the phone (d3c7fce1), app on plugin v0.2.2 / core v0.2.2
Related: B-0244, B-0248
Milestone: B-0068 (M2)
Lands in: libglitchcore, then glitch_vpn_core_plugin, then this app

## What happens

Several connect/disconnect cycles without pauses: a disconnect runs into the 5 s timeout
(`ACTION_DISCONNECTING` 23:20:46 → `ACTION_FINALIZE` 23:20:51), the next connect's TUN is up at
23:20:53, and from 23:20:55 the main thread is blocked for about two minutes; Android raises «not
responding». The main thread's stack, from MIUI's scout:

```
GlitchVpnService.nativeEngineTraffic (Native Method)
GlitchVpnService.refreshStats (GlitchVpnService.kt:342)
GlitchVpnService$startKeepAliveUpdates$runnable$1.run (GlitchVpnService.kt:464)
```

The keep-alive runnable reads traffic through JNI on the main looper; the core's `getXrayTraffic`
(`internal/core/xray.go`) takes `coreMutex`, which a start or a stop holds for as long as it runs.

## What should happen

No call into the core runs on the main thread: the notification's traffic read moves to a background
thread and posts its result. The core reads traffic without `coreMutex` (the stats manager captured
for the session, its counters atomic, as the balancer's selection watch already does). And why a stop
under rapid cycles runs into the 5 s timeout and the next start stays connecting is found and fixed
at its cause.

## Cause and fix, 2026-10-27 (branches, not pushed)

The cause is in the tun2socks fork: `engine.closeLocked` aborted the stack's endpoints before removing
the NIC, so a SYN arriving in between opened an endpoint `stack.Wait` then waited on through its SYN-ACK
retransmits (~127 s) while holding `_engineMu`; the core's stop gave up at 5 s, the next start held
`coreMutex` waiting on `_engineMu`, and the notification's traffic read waited on `coreMutex` on the
main thread. Branches `fix/no-core-call-on-main-thread`:
- tun2socks 0a24de8 (remove the NIC before aborting endpoints), ad1d359 (logger read under its lock);
- libglitchcore 796738b (traffic read without `coreMutex`, xray and awg), 7b0de5c (a stop cancels the
  liveness probe in flight), rebased on 8e10f7d;
- plugin a0c87c5 (the notification's traffic read on a background thread, a busy tick skipped).
57 fast cycles with heavy traffic on d3c7fce1: every stop ≤ 0.1 s, no ANR. Not run on Windows (the
fork's shutdown order on wintun needs elevation). A microsecond window remains in the fork: a forwarder
handler past its route lookup can still register an endpoint after the abort pass.

Left to do: review of the three branches, then the fork's tag v2.7.3, the core's `replace` bump, core
v0.2.3 (with 2fe0446..8e10f7d), the plugin's pin and the app's.
