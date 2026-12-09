# B-0184: The app reads `vmess://` links

Domain: data
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0173, B-0185
Milestone: B-0067 (M1)
Depends on: B-0173, B-0087
Size: S

## What happens

The link parser refuses `vmess://`, as `subscription.md` says today.

## What should happen

The link parser reads `vmess://` in the forms the core takes, with fixtures made up or redacted, and a
subscription carrying VMess imports it.

## Evidence

2026-10-21, core lane A2 (branch `lane-a2/protocols`): `ServerProtocol` gains vmess, tuic and anytls and the parsers produce them; in `engine_support.dart` xray carries vmess, mihomo carries vmess, tuic and anytls (a group holding TUIC or AnyTLS goes to mihomo). VMess differs per link: only mihomo carries alterId above 0, h2/http, the tcp HTTP header and skip-verification; only xray carries xhttp; neither carries kcp or quic. The ServerEvent `protocol` can be vmess, tuic or anytls.

## Card
Goal: A pasted link or a subscription carrying VMess, TUIC or AnyTLS imports those servers, and the app
runs each on an engine that carries it (B-0184 with B-0191 and B-0193).
Out of scope: the Supported formats block in the add stepper (the pages list vless, hysteria2, awg; a
change goes to the design first); protocol badges beyond the label the row already shows (B-0057).
Domains: data — `ServerProtocol` (`lib/data/sources/parsed_server.dart`) gains `vmess`, `tuic`,
`anytls`; `parseLink` (`lib/data/sources/link_parser.dart`) reads `vmess://` in both forms the core's
`internal/vmesslink` reads (v2rayN base64 JSON and the URI form), `tuic://` and `anytls://` in the forms
`internal/mihomoconfig` takes; the Clash reader (`clash_document.dart`) maps `type: vmess|tuic|anytls`;
a refused entry still shows its scheme only (`redactEntry`). vpn — `_supportedProtocols` in
`lib/data/vpn/engine_support.dart`: vmess on xray and mihomo, tuic and anytls on mihomo only; xray's
VMess refusals (alterId above 0, h2/quic, allowInsecure, a cipher outside auto/aes-128-gcm/
chacha20-poly1305/none/zero, security reality: core v0.2.0 `internal/xrayconfig/vmess.go`) keep such a
link off xray under `auto`, as `xrayCarries` does for the others.
Contract: core v0.2.0, read at `F:\projects\Glitch-VPN\libglitchcore` with `git show v0.2.0:<path>`.
Design: none. Copy: none (a protocol label is its scheme).
Done when: `flutter analyze` clean; parser tests per form with made-up fixtures (no live host, uuid or
password), Clash tests, engine-selection tests; `dart run tool/areas.dart --files` tests and the
conformance suite green; nothing is walked live without a real server of these protocols, which is said in the close.
Base: oss at 0e33ea3

## Done

ab1bfaa, 42bb1a5, 1946506, 9bc1412: the parser reads `vmess://` (both forms), `tuic://` and `anytls://` and Clash proxies of those types as the core v0.2.0 reads them (first value of an exact-case query key, Go-style trim, decimal ports, a well-formed authority); vmess runs on xray or mihomo, tuic and anytls on mihomo; what xray refuses stays off it under auto. Security- and style-reviewed. Not walked live: no server of these protocols at hand.
