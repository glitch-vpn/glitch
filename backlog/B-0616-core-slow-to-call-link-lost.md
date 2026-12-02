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
Base: libglitchcore main at fa02395 (v0.2.36)
