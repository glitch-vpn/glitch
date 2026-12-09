# B-0520: The device link can be held back by a host with many addresses, and some failures read «Code expired»

Domain: data
Kind: defect
Weight: gets in the way
Found: 2026-11-19, the fourth security pass on B-0473 part 1 (`lib/data/net/device_link/`, 960be704)
Related: B-0473

## What happens

1. The listener takes at most two waiting connections per remote address, but a host with several
   IPv4 addresses (secondary addresses, or unused LAN addresses claimed over ARP) gets past it: each
   connection that sends a share and stalls holds the listener for the 3 s tag deadline, so ten of
   them (five addresses) fill a client's 30 s wait, and refilling keeps the right phone out for the
   whole lifetime. A host spoofing the phone's own address can also evict its waiting connection.
2. Every `LinkClosed`, socket error, MAC failure and deadline under a client's `send` or `receive`
   reads «Code expired» (`_failureOfEndedLink`, `link_client.dart`), as does any chunk, error or end
   while idle (`LinkWire`): a Wi-Fi drop or a forged reset tells the person the code expired.

## What should happen

1. The right peer gets through while a hostile LAN host is present, or the wait is no longer than the
   client is willing to wait.
2. «Code expired» only for a refused connect and for a clean end of the stream while idle; a socket
   error, a MAC failure or a deadline reads as the link being lost («TV not reached» or its own words,
   decided when the screens map failures).

## How to see it

The reviewer's probes: `probe_test.dart` (the multi-address test, deadlines scaled tenfold: one
address `Ok` at 584 ms, three at 1784 ms, eight `LinkPeerNotReached` at 3005 ms).

## Evidence

The fourth security pass, 2026-11-19; nothing escapes, and the three-try limit holds.

2026-11-24, the QA walk of B-0473 at oss 453a6e0b: a mistyped port at the TV's address, refused at once,
reads «Code expired. Press New code on the TV» after 1.5 s, which sends someone who mistyped the port to
the TV. A code that expired during the phone's handshake read «Connection lost. Try again».

## Notes

Serving a few handshakes at once keeps the limit (the count is decided synchronously); or keep the
queue no longer than the client waits (16 × 3 s is 48 s against 30 s) and leave the rest in the backlog.

## Done

bcc914f8, 0b7f7884. The TV's listener runs up to four handshakes at once and bounds the operating
system's accept queue so that what waits ahead of a newcomer fits in the phone's 30 s; what follows a
verified tag still takes a turn, so the three-try limit holds, and a connection that times out waiting
for its turn has its key wiped. A host stalling from more addresses than the bound can still keep the
queue full: it costs the right phone a retry, never a try of the code (`docs/map/data.md`). «Code
expired» now reads only for a refused code and a clean end while idle; a socket error, a MAC failure or
a deadline reads «Connection lost», a refused connect «TV not reached», including a TV whose listener
has already closed. Two security reviews; the reviewer's probes pass on Windows loopback (Android's
dropped-SYN retry not exercised). The whole suite passed at the merge (7214 tests).

## Cost

One builder in two rounds, about 230k tokens; one security review with probes.
