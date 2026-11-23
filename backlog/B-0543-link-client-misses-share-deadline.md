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

## Done

2026-11-24, 218c0abc..56ea5ed2: the client works out its generator and public share before it opens the
connection, so its share leaves at once. The precompute counts against `connectionDeadline`, and a fresh
scalar is drawn per Connect. The scalar is held across the connect in a `_PreparedShare` that is wiped on
every path out, and the generator is wiped as soon as the share exists. A late step stops before drawing
a scalar. A test with two 300 ms steps against a 500 ms share deadline failed on the old order.
Security review: nothing blocking, the scalar measured wiped on ten paths, part 1 and 1b holding; its
note that a slow share step also reads «Code expired» went to B-0542. Style review: two comments fixed.
The whole suite passed (6245). Not walked on the stick: the next walk of the link takes it.
- Cost: domain-dev (Sonnet), about 93k tokens, about 14 tool calls over three rounds, about 9 minutes;
  security-reviewer (Opus), about 21k for this pass, 6 calls, 5 minutes; style-reviewer, about 46k, 7
  calls, 1 minute.
