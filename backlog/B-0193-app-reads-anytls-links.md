# B-0193: The app reads `anytls://` links

Domain: data
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0175, B-0194
Milestone: B-0067 (M1)
Depends on: B-0175, B-0087
Size: S

## What happens

The link parser does not know `anytls://`.

## What should happen

The link parser reads `anytls://` in the forms the core takes, with fixtures made up or redacted, and a
subscription carrying AnyTLS imports it.

## Evidence

2026-10-21, core lane A2 (branch `lane-a2/protocols`): `ServerProtocol` gains vmess, tuic and anytls and the parsers produce them; in `engine_support.dart` xray carries vmess, mihomo carries vmess, tuic and anytls (a group holding TUIC or AnyTLS goes to mihomo). VMess differs per link: only mihomo carries alterId above 0, h2/http, the tcp HTTP header and skip-verification; only xray carries xhttp; neither carries kcp or quic. The ServerEvent `protocol` can be vmess, tuic or anytls.
