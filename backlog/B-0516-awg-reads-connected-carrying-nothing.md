# B-0516: An awg session whose server never answers reads «Connected» for minutes

Domain: vpn, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-18, qa on the TV stick (B-0469 slice 9); seen first in slice 8's walk, 2026-11-17
Related: B-0487, B-0290

## What happens

On the stick, an awg session to a server the diagnostics call unreachable reads «Подключено» for more
than four minutes with 0 B down and 0 B up, and Info shows «Ещё не получен» for both exit addresses.
Nothing tells the user the tunnel carries nothing.

## What should happen

When the liveness probe never succeeds, the session says so (the exit echo and the probe already know),
the way an xray or mihomo session whose server does not answer does, or the choice is made deliberately
and written in `docs/map/vpn.md`.

## How to see it

The stick's «Мои серверы» awg config (its server does not answer from that network), connect, wait.

## Evidence

qa, 2026-11-18: «Подключено», 0 B both ways, both exits «Ещё не получен» after 4+ minutes; diagnostics
on the same server «Недоступен». Slice 8's walk, 2026-11-17: «an awg session read connected with rx
barely moving».

## Notes

awg has no connection state of its own: its handshake can fail silently, so «up» comes from the TUN.
Whether the app marks a session with no successful liveness probe, and after how long, is the question.

2026-11-23, the walk on the phone: not awg alone — a vless grpc server that carries nothing stayed «Подключено» for over a minute on both xray and mihomo, 0 B down, the request through the tunnel timing out, IPv4 «Ещё не получен».
