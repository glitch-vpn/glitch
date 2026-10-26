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
