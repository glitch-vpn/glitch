# B-0543: A slow phone can miss the TV's two-second share deadline and read «TV not reached»

Domain: data
Kind: defect
Weight: gets in the way
Found: 2026-11-23, the walk of B-0473 part 1b on the stick
Related: B-0473, B-0542

## What happens

The device link's client opens the TCP connection first and only then works out its share: the
generator and the public share, two worker steps (`link_client.dart`, `_handshake`). The listener drops
a connection that sends nothing within `linkShareDeadline`, 2 s (`link_channel.dart`). On the walk,
with debug builds and a weak Wi-Fi link, one Connect in seven read «TV not reached» after 2.4 s while
the TV was listening and reachable.

## What should happen

The client has its share ready before it connects, so the share leaves at once, and a slow device or a
cold worker never spends the listener's two seconds.

## Notes

Part 1 had the same order (the walk checked `eb686147^`); part 1b may make a miss more likely while a
worker is cold. Working out the generator and the share needs only the code, which the client has before
it connects. The protocol and its messages do not change. A security review goes with the fix, as with
any change in the folder.
