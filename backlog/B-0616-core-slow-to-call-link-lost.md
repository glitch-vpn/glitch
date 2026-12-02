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
