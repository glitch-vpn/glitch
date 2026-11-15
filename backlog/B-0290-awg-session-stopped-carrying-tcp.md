# B-0290: An awg session once stopped carrying TCP while the app showed it connected

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-27, the awg walk on d3c7fce1 (core v0.2.4), seen once, not reproduced
Related: B-0270, B-0179

## What happens

The first awg session after a cold start passed the exit-IP check about 15 s in; about 30 s in every TCP
connection failed within ~15 ms (TLS `SSL_ERROR_SYSCALL`, plain HTTP «Empty reply») while ICMP was still
answered at ~1.3 ms (a local answer, likely), the app showed «Подключено» and the notification's counters
stopped. Disconnect and connect fixed it. A 90 s and a 120 s hold after a fresh cold start (20/20 and
26/26 probes) did not bring it back; logcat had no engine line around it.

## What should happen

Find it if it returns: keep the core's log for an awg session on the phone (handshake times, the peer's
last handshake, the TUN read/write loop) and catch the moment TCP stops; the liveness probe should then
read the link as down rather than leave the session «connected».

2026-10-28, an awg config on mihomo (Auto), d3c7fce1, core v0.2.5: a 3-minute hold answered 13/13 exit-IP
probes; short sessions probed at +4 s and +18 s failed 4 of 16 (curl rc 35 SSL connect, rc 28 timeout),
both probes of one session failing. Tunnel, server or probe — not told apart; no engine line reaches
logcat (the core's log goes through its event stream: catch it in the app's log view).

## Soak, 2026-11-15

Not reproduced on core v0.2.18: five cold-start sessions on the awg server (Engine Auto → mihomo), ~70 min, 976 probe rounds every 2-5 s — TCP never stopped while the app said connected; status, notification and the awg UDP socket stayed up. What did show, in three of the five sessions and on the session found running: single TCP connections through the awg tunnel failing on their own, 0-10% of HTTPS fetches — curl timeouts at 8 s, and resets at exactly 5.01 s (SSL error) or 5.005 s (empty reply, the card's symptom); slow successes at 3.1-3.4 s and 6.6 s. The same fetches over the same Wi-Fi without the tunnel: 0 of 141. No log line at Debug. The exact 5 s fits mihomo giving up its outbound dial and resetting the app's connection. Logs and the soak script: the session scratchpad's `B-0290-qa/`. Note for a soak: a TCP connect probe proves nothing on mihomo (its TUN accepts locally); the notification's counters include Marionette's traffic during a walk.
