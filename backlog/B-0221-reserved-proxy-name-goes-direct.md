# B-0221: A server named after one of mihomo's built-in groups sends every connection outside the tunnel

Domain: vpn
Kind: defect
Weight: blocks a release
Found: 2026-10-21, the security review of core lane C (already on core main before it)
Related: B-0065, B-0097
Milestone: B-0068 (M2)
Size: S
Lands in: libglitchcore, then glitch_vpn_core_plugin (new ref)

## What happens

A link whose remark is `GLOBAL` takes the name of mihomo's built-in `GLOBAL` selector, which points at
DIRECT: the rules read `MATCH -> GLOBAL` and every connection leaves outside the tunnel, while liveness
and the echo succeed directly, so the session reads as connected. In a balancer, the `vpn` url-test
group gains `GLOBAL` (DIRECT) as a member and can pick it. Remarks come from the subscription, so a
provider or whoever controls the subscription can cause it. DIRECT, REJECT, REJECT-DROP, PASS and
COMPATIBLE are refused at start; a link named `vpn` beside another fails the start with a loop.

## What should happen

`uniqueName` (`internal/mihomoconfig/mihomoconfig.go:510`; `Target` :462, `ProxyNames` :475, the target at
:160) treats mihomo's reserved names and `GroupTag` as taken and renames the proxy, so no remark can
alias a built-in group. A test per reserved name, end to end, that traffic reaches the server.

## Evidence

Measured by the reviewer with one link `vless://…#GLOBAL`: 0 connections reached the server through a
counting relay; `GLOBAL` is a Selector whose `Now()` is DIRECT.

## Done

libglitchcore main e418544 (2026-10-21): mihomo's reserved names (DIRECT, REJECT, REJECT-DROP,
COMPATIBLE, PASS, PASS-RULE, GLOBAL, from `config.parseProxies` in the pinned mihomo) and the balancer's
group tag are taken before any link is named; a unit test reads the names from mihomo itself and a smoke
test proves traffic reaches the server for each. The app gets it with the core release (B-0104) and the
pin (B-0087); the card moves out of `private/` then. One run in six of the internal suite failed three
loopback-port tests, not reproduced in five reruns: watch for a port flake.
