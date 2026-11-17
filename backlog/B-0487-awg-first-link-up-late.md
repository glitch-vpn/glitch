# B-0487: On awg, the tunnel reads as up about eleven seconds after the start

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-16, qa's walk of B-0481 on the phone, core v0.2.21, core log at Debug
Related: B-0481, B-0290

## What happens

On an awg server the liveness probe's first DNS for `www.google.com` goes out at 22:44:33.696, before
the awg handshake (33.764). It fails after 5 s (`dns resolve failed: couldn't find ip`), the probe waits
5 s more and retries, and `internet through tunnel is up` comes at 22:44:43.95: about 11 s after a start
whose handshake took 70 ms. Everything that waits for link-up waits with it, the exit echo among them.

## What should happen

The first probe meets a tunnel whose handshake is done, or a failed first DNS is retried at once rather
than after the probe's interval, so link-up follows the handshake by about one round trip.

## How to see it

Connect through an awg server with the log at Debug; compare the handshake's time with `internet through
tunnel is up`.

## Notes

The order of the first DNS and the handshake is older than B-0481; B-0481 made it visible, because the
first IPv6 verdict waits for link-up.

## Evidence, 2026-11-16 (qa, core v0.2.22 on the phone)

Fresh connects on awg came up at +16.7 s, +10.2 s and +10.2 s. After a switch from vless to awg, link-up
took +11.3 s once and 0.23 s once. The late one also left the echo's first AAAA query for
`api6.ipify.org` unanswered, retried 5 s later, so the IPv6 verdict came about 20 s after the switch.
IPv6 stayed held throughout, as B-0481 now does.
