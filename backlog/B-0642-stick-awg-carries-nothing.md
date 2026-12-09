# B-0642: A server that never answers reads Connected

Domain: vpn, platform
Kind: defect
Weight: blocks a release
Found: 2026-12-03, the TV walk on the stick (`io.github.glitchvpn.debug`, a debug build of a88064a76)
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

## Measured on the stick, 2026-12-03
`io.github.glitchvpn.debug` at 9b11706b5, My servers › `192.0.2.225:585` (awg), a server that no longer exists.
Connected at 21:51:53 and held Подключено for 5 minutes, checked every 10 s: 0 B down and 0 B up, Info's
IPv4 and IPv6 «Ещё не получен». At 1m50s `ping -c 20 1.1.1.1` (100 % loss) put packets into the tun, and the
upload counter still read 0 B; Подключено to the end. The idle probe (30 s idle, then two failures) should have
called the link lost by about 60–70 s. A vless server on the same stick: Подключено within 10 s, 32.3 KB down,
the exit's address arrived. The core writes nothing to logcat; the app's Logs level was Off.
Suspected: the core does not read the awg engine's byte counters (sent stays 0 with packets going out), so the
silence and stall paths cannot fire, and the idle probe's failure does not reach `linkUp` on awg. Not yet known:
whether the phone (64-bit) behaves the same — check with a made-up awg config to an unroutable address
(192.0.2.0/24) and a generated key — and what the core logs at Debug.

## Cause, 2026-12-03
The phone (64-bit), a made-up awg config to 192.0.2.10:51820: the same — Подключено for 3 minutes, 0 B both
ways. The core knew within 11 s (`warn mihomo: internet through tunnel is DOWN`) and reported
`"linkUp":false` every second after. The app ignores it by rule: `lib/features/home/application/link_lost.dart`
counts a link lost only once it was seen up («a link that was never seen up is not lost, so a tunnel that is
up on a dead network reads Connected»). The upload counter at 0 is the core's own (`tx=0`): nothing left
through the dead peer, only WireGuard handshake retries. Not a core defect.

## Decision needed
What the app shows when the server never answers: stay Connecting until the first successful probe and fail
with «the server does not answer» after a timeout (Auto tries the next server), or read Reconnecting, or keep
Connected. Asked as q89.

## Decision, 2026-12-03 (q89)
A link the core reports down reads Reconnecting whether or not it was ever up, and the tunnel holds; the
person: it does not mislead — the app is still trying to reach the server.

## Card
Goal: a connected session whose link the core reports down reads Reconnecting even if the link was never up.
Out of scope: a hint to change the server; the balancer's move off a dead server in Auto.
Domains: app-ui — `lib/features/home/application/link_lost.dart` (drop the «was seen up» condition; a null
`linkUp`, before the first conclusive probe, still reads Connected), its doc comment, and `docs/map/vpn.md`
or `docs/map/app-ui.md` where they state the old rule.
Contract: `VpnStats.linkUp`.
Design: K9's Reconnecting, as drawn.
Copy: none.
Flows: the sections `dart run tool/areas.dart --files <changed files>` names.
Done when: a test shows a session whose first conclusive `linkUp` is false reads Reconnecting, and one whose
`linkUp` is null reads Connected; named tests pass; `flutter analyze` clean; `tool/merge_task.dart <branch>
--dry-run` passes; walked on the phone with a made-up awg config to 192.0.2.10 (Reconnecting within ~15 s).
Base: oss at the commit this card lands on

## Done
29e647fac — a link the core reports down reads Reconnecting whether or not it was ever up; a null `linkUp` before the first conclusive probe still reads Connected. Walked on the phone with a made-up awg config to 192.0.2.10: Подключено at 2 s, Переподключение by 21 s. The stick still holds the dead 192.0.2.225 server in My servers; the person replaces it with the live config.

## Cost
- qa, Opus: two walks (stick 123k, phone 140k).
- fullstack, Sonnet: 150k tokens, 58 tool calls, 14 min.
