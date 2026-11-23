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
