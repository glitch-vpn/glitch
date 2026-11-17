# B-0482: The exit-address echo for IPv6 retries several times a second

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-16, the TV stick walk of B-0468 (qa), the awg server with no IPv6 exit, core log at Debug
Related: B-0481, B-0097

## What happens

About thirteen minutes into the session, the core dialled `api6.ipify.org:443` several times a second
(21:04:31.384, .684, .830, 32.003, …), apparently the IPv6 echo retrying against an exit that has no IPv6.
CLAUDE.md allows one echo per session, naming the exit's IPv4 and IPv6. Seen in the log screen only;
the dials were not counted.

## What should happen

One echo per session. An exit with no IPv6 answers «none» once, and the echo is not repeated; the
session's IPv6 state is known from then on (B-0481 can use it).

## Evidence, 2026-11-16 (qa, core v0.2.21 on the phone)

The endless retrying is gone: one round per connect, per server change and per link-up, nothing repeated
in about five minutes after. One round is still a burst of about ten IPv6 dials in about two seconds,
backing off from about 12 ms to 1 s (22:44:44.01–46.14 and 22:52:41.5–43.3), against an exit where each
dial fails at once with `network is unreachable`. Taken into B-0481's core round 2.

## Done

Core v0.2.22 (19a7cc5): an echo or a probe through a pinned exit dials it directly, once per address the
name resolves to, instead of through mihomo's tunnel handler, which redialled a failed outbound ten
times. A test reproduces the burst. Walked on the phone at 04fe533e: each round resolved the echo hosts
once, with one AAAA query asked again after a 5 s silence. The pinned dials are not logged, so the count
of dials is checked by the test, not on the device.
