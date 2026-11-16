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
