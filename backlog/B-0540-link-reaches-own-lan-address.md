# B-0540: The device link's client accepts the device's own LAN addresses

Domain: data
Kind: defect (security)
Weight: gets in the way
Found: 2026-11-23, the security review of B-0473 parts 2b-i and 3a-i
Related: B-0473, B-0520

## What happens

`isLinkAddress` refuses loopback but accepts any private IPv4, including the phone's or computer's own
LAN address and its virtual adapters' (on this machine 192.168.1.9 and a 172.30.x adapter). A code
whose address is one of those makes `openLinkToSend`/`openLinkToReceive` connect to a local service
bound to 0.0.0.0, which the loopback refusal was meant to keep a scanned code away from. Only a CPace
share leaves before a proven tag, so the exposure is a connection and one handshake message to a local
port of the attacker's choosing.

## What should happen

The client refuses an address that is one of this device's own interfaces, as it refuses loopback.

## Notes

Part 1 behaviour, not new in 2b-i or 3a-i. It weighs more once a `glitchvpn://link/…` link from outside
fills the address (part 3a-ii): fix it before or in that part. In 3a-ii, «To <TV>» must also show the
address beside the name for a link from outside (`docs/map/data.md`).

## Done

19417a5a, merged with B-0473 part 3a-ii. `openLinkToSend` and `openLinkToReceive` refuse an address
that is one of this device's interfaces (`listOwnAddresses()`, `link_address.dart`, through
`NetworkInterface.list` with loopback and link-local), as they refuse loopback. A list that fails or
does not answer within the connection deadline refuses too, as `LinkPeerNotReached`.
- **Checked:** the security review refused this machine's own 192.168.1.9, 192.168.137.1 and
  172.30.192.1 with a listener bound on 0.0.0.0 that accepted no connection, and a list that never
  answers ended in `LinkPeerNotReached` at the deadline. A local VM's address behind a host-only switch
  is not an interface: B-0555.
- **Not yet checked:** `NetworkInterface.list` on the phone (Android 13, MIUI), the first call there;
  the walk of part 3a-ii covers it.
- Cost: built inside B-0473 part 3a-ii (see its card).

