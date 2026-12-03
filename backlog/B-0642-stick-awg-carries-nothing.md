# B-0642: On the TV stick an AmneziaWG connection carries no traffic

Domain: vpn, platform
Kind: defect
Weight: gets in the way
Found: 2026-12-03, the TV walk on the stick (`io.github.glitchvpn.debug`, a debug build of 76a64a023)
Related: B-0468, B-0469, B-0616

## What happens

On the stick (Android TV 10, 32-bit userspace), Connect on the AmneziaWG server in My servers reaches
Connected, but nothing goes through: the counters stay at 0 B, the exit's address never arrives, a ping to
1.1.1.1 loses every packet, and the Inspector shows only DNS queries to 1.1.1.1:53. The stick's own network
works (Wi-Fi home-wifi on 2.4 GHz, a ping to 1.1.1.1 without the VPN answers in 31–51 ms). The same day on the
phone (64-bit) an AmneziaWG server, 192.0.2.42, connected and its exit answered with IPv4 and IPv6.

## What should happen

The connection carries traffic, or, if the server does not answer, the app says the link is lost
(Reconnecting) rather than Connected.

## How to see it

Stick, `io.github.glitchvpn.debug`, My servers › the AmneziaWG server › Connect; watch the counters and
Info's exit address; `adb shell ping -c 3 1.1.1.1` while connected.

## Notes

On 19 Nov 2026 the stick's AmneziaWG server connected and carried traffic. Since then the core moved to
v0.2.37 (traffic-based liveness, B-0616). Not yet known: whether the stick's server is the phone's
192.0.2.42 or another one, whether it answers from another device, and why Connected held with no
traffic (the liveness probe should have called the link lost).

## The person, 2026-12-03
The stick's AmneziaWG server is most likely 192.0.2.225, which the person deleted long ago; the live one is 192.0.2.42:585 (on the phone). That explains no traffic. It leaves the question of the card: the app held Connected on a server that does not answer, where the traffic-based liveness (B-0616) should call the link lost. Check that on the dead server before replacing it.
