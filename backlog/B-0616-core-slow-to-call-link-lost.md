# B-0616: The core takes about a minute to call a link lost

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-12-02, the walk of B-0605 on the phone, core v0.2.35
Related: B-0605, B-0615

## What happens

With Wi-Fi cut under a connected awg tunnel (no mobile data to fall back on), the core logged `internet
through tunnel is DOWN` 49 s after the cut, and «Переподключение» showed 48–60 s after it; a 46 s cut never
showed it. The status reads «Подключено» all the while. When the link came back the tunnel was up within
5 s and the status back within 20 s.

## What should happen

A lost link reads as such within a few seconds of the probe failing, so «Reconnecting» means what it says.

## How to see it

The phone, connected on awg: `adb -s d3c7fce1 shell svc wifi disable`, then `enable` after two minutes;
watch the status and the core's log at Debug.

## Notes

The core calls a link lost after two failed probes (8 s timeout, a 5 s quick interval, 20 s between probes
while up), which reads as 10–20 s on paper; measure where the rest goes. Also seen on the same walk: a
Stop pressed 100 ms into a connect logged `stopped during startup; not publishing connected state`, then
within the same millisecond `Interface state was Down, requested Up, now Up`, then `Mihomo shutting down`.
It ended clean, with no tunnel left up, but the order is worth a look while the probe's timing is.

## Card
Goal: A link that drops under a connected tunnel reads as lost within a few seconds of the probe
failing, so «Reconnecting» shows soon after the cut and not a minute later.
Out of scope: how the app draws «Reconnecting» (B-0615 settled it from `VpnStats.linkUp`); the
diagnostics.
Domains: vpn — the core (`libglitchcore`): the liveness probe's timing and what it waits on between the
cut and «internet through tunnel is DOWN»; the order of the stop logged during a startup, if it is a
defect. No app change is expected; if `linkUp` needs another shape, say so before changing the plugin.
Contract: none — `VpnStats.linkUp` keeps its meaning, only its timing changes.
Design: none.
Copy: none.
Flows: the core's own CI; the walk on the phone.
Done when: the time from the cut to «DOWN» is measured and broken down before the fix (in tests with a
fake clock where the probe allows, and on the phone with `svc wifi disable` on awg and on a vless
server); after the fix the core calls the link down within about 10–15 s of the cut and up again as
quickly when it returns, with no false «down» on a slow but working link; the core's gate passes; a local
Android build is walked on the phone (`LIBGLITCHCORE_LOCAL`), and the release chain is the coordinator's.
Base: libglitchcore main at 94d9ebd (v0.2.36)

## Done
libglitchcore v0.2.37 (8485391 … a1f5fc3, with B-0488's d0bc441 … ed6d5ea): the liveness probe decides by
the tunnel's own traffic — bytes the main exit answers with prove the link, a flow that sent and heard
nothing for the silence window is probed at once, an idle tunnel on the idle interval, two failures call
it down; the probe's own bytes and traffic routed direct, blocked or to another server count for nothing
(a counting dispatcher on xray, `carriedByExit` on mihomo); probes keep a 5 s floor and back off, two in
flight at most; every timing is an `EngineStart` option (timeout 8, quick 2, idle 30, silence 3, stall 3);
`lookupRetransmitting` pauses between failures. glitch_vpn_core_plugin v0.2.40 carries the options; the
app pins it (13e2cbe79). Walked on the phone with the release: Home reads «Переподключение» 5.3–8.9 s after
a cut under traffic (about 15 s idle), «Подключено» 4.7–7.3 s after Wi-Fi returns; it began at 49 s.

## Cost
- domain-dev, Sonnet, four rounds (the first by one agent, then three fresh ones as each ran out of
  context): about 235k, 324k, 357k and 324k tokens, 2–3.5 h of walks and tests in all.
- security-reviewer, Opus, four rounds: 113k, 236k, 203k, 152k tokens; 1, 3, 1 and 0 blocking findings.
- qa, Opus, medium: the release walk, 138k tokens, 15 min, five checks passed.
