# B-0191: The app reads `tuic://` links

Domain: data
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0174, B-0192
Milestone: B-0067 (M1)
Depends on: B-0174, B-0087
Size: S

## What happens

The link parser refuses `tuic://`, as `subscription.md` says today.

## What should happen

The link parser reads `tuic://` in the forms the core takes, with fixtures made up or redacted, and a
subscription carrying TUIC imports it.

## Evidence

2026-10-21, core lane A2 (branch `lane-a2/protocols`): `ServerProtocol` gains vmess, tuic and anytls and the parsers produce them; in `engine_support.dart` xray carries vmess, mihomo carries vmess, tuic and anytls (a group holding TUIC or AnyTLS goes to mihomo). VMess differs per link: only mihomo carries alterId above 0, h2/http, the tcp HTTP header and skip-verification; only xray carries xhttp; neither carries kcp or quic. The ServerEvent `protocol` can be vmess, tuic or anytls.

## Done

cfddf94, cddbb48, 0d3c1a2, 4f803f2: the parser reads `vmess://` (both forms), `tuic://` and `anytls://` and Clash proxies of those types as the core v0.2.0 reads them (first value of an exact-case query key, Go-style trim, decimal ports, a well-formed authority); vmess runs on xray or mihomo, tuic and anytls on mihomo; what xray refuses stays off it under auto. Security- and style-reviewed. Not walked live: no server of these protocols at hand.
