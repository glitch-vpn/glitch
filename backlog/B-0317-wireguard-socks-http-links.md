# B-0317: The app does not read `wireguard://`, `socks://` or `http://` links

Domain: data, vpn
Kind: feature
Weight: gets in the way
Found: 2026-10-28, the person's review of how strict the rules are against other clients
Related: B-0177
Milestone: B-0067 (M1)

## What happens

`wireguard://`, `socks://` and `http://` server links are refused (`subscription.md`), while v2rayNG and Hiddify read them and mihomo carries them. `ssr://` and Hysteria v1 stay refused: dead protocols.

## What should happen

The person, 2026-10-28: add them. The parser reads each into a server, the engine mirror knows which engine carries it, the core builds it, and the pages list it. socks and http also serve as chain hops (B-0177).
