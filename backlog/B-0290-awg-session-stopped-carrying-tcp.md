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

## Investigation, 2026-11-15

Core v0.2.18, d3c7fce1, the same awg server, Auto → mihomo, mihomo v1.19.33 read at the pin. The 5 s resets
are mihomo's outbound dial to the exit timing out. At Debug the app's log shows
`[TCP] dial vpn (match DomainRegex/.) … error: dial tcp …:80: context deadline exceeded`, followed by
`ProxyGroup: vpn first failed`. The soak's «no log line» was Logs set to Off. The cap is mihomo's
constant `C.DefaultTCPTimeout` (`tunnel/tunnel.go:574`, 5 s), which the core cannot change without a fork.
Every measured dial delay sits on a SYN retransmit step of the userspace stack that dials through awg
(1.1 s, 3.1–3.4 s, 6.6 s). A wait of 5 s or more is reset.

- MTU ruled out: the lost packets are SYNs, a 3 MB download ran at 1.1–1.4 MB/s with no stall, and UDP
  loses too.
- The awg handshake ruled out: handshakes run every 120 s and answer in 50–70 ms, the slow fetches fall
  between them, and the UDP socket had 0 receive drops.
- What the loss looks like: NTP round trips to one address answered 40/40 with the tunnel off and 20/25
  and 30/40 with it on during a bad period. The loss comes in episodes: one session ran clean for 6 and
  then 25 minutes; another went bad after 90 s and stayed bad for about 200 s. A reconnect cleared a
  lasting bad period, and eight fresh sessions were clean. During one bad period some destinations
  stayed clean while others did not.
- A vless server on the same Wi-Fi at the same time showed 0/60 slow.
- ICMP from the PC to the awg server lost 8 of about 880 pings in one stretch.

Conclusion: the evidence points to loss on the path between the phone and this one awg server (or the
server's upstream), which mihomo's 5 s dial cap turns into resets. It does not point to the core. Not
shown at the packet level. What would settle it: the same config from a second awg client at a bad
moment, or a capture on the server. Both need the person. Patching mihomo's cap is not recommended.
Probe scripts and outputs: the session scratchpad's `B-0290-inv/`.

Waiting on the person, 2026-11-16: close it as loss on that server's path, with mihomo's 5 s dial cap
noted, or run the same config from a second awg client at a bad moment.

## Done, 2026-11-16

Not a core defect: the loss is on this server's path. The person asked for a second client. AmneziaWG
3.1.20260814 (kernel TCP) and Glitch (mihomo) ran the same awg config on d3c7fce1, back to back, for
50 minutes each, with the same probes:

| | AmneziaWG | Glitch |
|---|---|---|
| Fetches slow (≥0.9 s) or failed | 18.7% | 18.1% |
| NTP round trips lost | 16.3% | 20.7% |
| PC ping to the server lost | 0/2997 | 0/2998 |

Under both clients the slow fetches sit on the same SYN-retransmit steps (1 s, 3 s, 6–7 s). Only
under Glitch does a streak become a failure (1.2% of fetches), because mihomo's fixed 5 s dial cap
resets the connection where a kernel stack keeps retrying. The loss comes and goes over hours: earlier
sessions had clean stretches, while this time it held for both runs. The config's MTU is 1280 and its
keepalive 25 s. Whether the drops happen phone→server or server→phone needs the server operator's
view. The probes and per-window tables are in the session scratchpad's `B-0290-inv/`.

## Cost

Investigation (Sonnet): 219k tokens, 139 calls, 97 min; the second-client round 302k tokens, 124 calls,
118 min. No review: no code changed.
