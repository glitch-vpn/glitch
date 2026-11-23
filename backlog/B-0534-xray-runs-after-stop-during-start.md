# B-0534: Under load, xray may keep running after a stop sent during its start

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-23, the fixes of the core's test branches (B-0494, B-0505)
Related: B-0505, B-0514

## What happens

`TestSmoke_XrayStopDuringStartEndsTheSession` fails under load with «xray runs after a stop sent during
its start» (`internal/smoke/traffic_smoke_test.go:163` on the core's main): 4 of 120 runs with 8 parallel
processes on main, 2 of 120 on the smoke split, and once in a full Windows run (`with_tun2socks
no_mihomo`). Not looked into: it may be a race in the core's stop-during-start, not the test.

## What should happen

A stop sent while xray starts always leaves no xray running, under load too.

## How to see it

In the core: run the smoke suite (`-tags "integration with_gvisor" ./internal/smoke/ -run
TestSmoke_XrayStopDuringStartEndsTheSession -count=120`) with 8 processes at once.

## Notes

Also seen once under load: `TestSmoke_Mihomo_AmneziaWG3`'s ping timed out (`wireguard_peer_smoke_test.go:117`, 5 s).

## Done

2026-11-23, the core v0.2.34, through the plugin v0.2.36. The cause was in the core, not the test. A
start counts as running from its request to its goroutine's return. A stop that took the core while a
start still waited for it found nothing to close and reported Disconnected, and the start then saw its
generation ended and returned. In that window a caller told «disconnected» read the engine as running.
The engine session now tracks its starts in flight by the generation they began under, and a stop
reports Disconnected only once the starts it ended have returned (ce123b4). If a later start owns an
engine by then, the stop says nothing and that start reports for it; otherwise Disconnected goes out
under the core's lock, so no Connected gets in front of it (e87345a). The same review found three more
orderings, all fixed in v0.2.34:
- a sink registered during a start was replayed «Connected» for an engine with no instance (015cefb);
- a start announced Connecting before it counted itself, so a stop settling in the gap reported
  Disconnected after it (c491a0a);
- a replay landed on an engine still starting instead of the one up (e1b2102).

Before the fix, with 8 processes, the smoke test failed 4 of 960 runs on the xray-only composition and
10 of 960 on the full one. The core's CI passed on its first run after it. The plugin changed only its
pin; the FFI header is the same, so its bindings are too.
