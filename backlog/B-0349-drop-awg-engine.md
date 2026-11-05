# B-0349: AmneziaWG runs on mihomo alone; the awg engine goes

Domain: vpn, platform, data, app-ui
Kind: decision
Weight: gets in the way
Found: 2026-11-05, the person, after the awg-against-mihomo measurement
Related: B-0246, B-0290, B-0337, B-0059

## What happens

The core carries a third engine, awg (amneziawg-go), that runs AmneziaWG and WireGuard links as plain L3:
it ignores routing, DNS records and the domain strategy, `auto` never picks it, and it runs only when
pinned. mihomo already runs the same links (`amnezia-wg-option`, AWG 1.0, 1.5 and 2.0 parameters mapped by
`mihomoconfig.amneziaOption`). On the phone (one server, 2026-11-05) mihomo was faster (+32 % down, ttfb
0.24 s against 4.3 s, no timeouts against 12 of 30) at about twice the CPU. awg's own Wintun binding is
also what would bring back the two-Wintun conflict once B-0246 lands.

## What should happen

The person, 2026-11-05: drop awg. AmneziaWG and WireGuard links (`awg://`, `wireguard://`, `wg://`, raw
`[Interface]`) run on mihomo; the awg engine, its build tag, its Wintun use, its DNS ladder and every
engine list or setting that names it go, in the core, the plugin and the app. Delete rather than deprecate.

## Card
Goal: AmneziaWG and WireGuard connect on mihomo; nothing in the core, the plugin or the app names an awg engine.
Out of scope: B-0246 (one TUN layer), which follows on the result; the engine pin control (B-0059).
Domains: vpn (libglitchcore: the awg engine, its compositions and CI matrix, `wintun.dll` if nothing else loads it; the parsing in `awgconfig` stays for mihomo), vpn (the plugin: `connectAwg`, the awg pick and its debug hooks, the FFI exports it calls, bindings regenerated), platform/data/app-ui (this app: engine lists in `engine_support.dart`, the strategy engine, the awg branches of the assembler and `connect`, the awg DNS ladder, docs)
Contract: the core's FFI after the awg exports go, and the plugin API after `connectAwg` goes
Design: none expected — check no frame names awg as an engine
Copy: remove any string naming the awg engine (not the protocol «AmneziaWG», which stays)
Flows: an AmneziaWG connect on the phone and on Windows (elevated), with a routing rule and DNS applied
Done when: each repository's gate; the app's whole suite; an AWG link connects on mihomo on the phone with a rule applied
Base: libglitchcore main at b642655; plugin main at cc33528; oss at the commit that lands this card

## Done

libglitchcore v0.2.13 (872ae7d), plugin v0.2.13 (333d5db), app 3dbaf5e1 (schema v23 moves a stored `awg` pin to
auto). Every WireGuard/AmneziaWG link kind runs on mihomo; the core rejects malformed AWG chains, bounds the junk
sizes and Itime, names the peer that carries traffic. Walked on the phone: an AWG server connects on mihomo, a
block rule applies, DNS resolves. Not walked: an elevated Windows connect. The first request after a connect is
slow (B-0353). The pages lost the engine (design/, untracked).
