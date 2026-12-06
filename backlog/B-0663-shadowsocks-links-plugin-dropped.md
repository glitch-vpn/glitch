# B-0663: A Shadowsocks link's plugin is dropped without a word

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-12-06, Grok's review of Core B (B-0460), libglitchcore `internal/xrayconfig/xrayconfig.go` (the ss
parser's base64 branch) and `internal/mihomoconfig/mihomoconfig.go` (its ss parser)
Related: B-0460

## What happens
The core's Shadowsocks parsers cut a link's query off before reading it, and neither reads a `plugin` parameter
(SIP003: `simple-obfs`, `v2ray-plugin` and the like). A link that needs a plugin is accepted, builds a plain
Shadowsocks outbound, and fails to connect against a server that expects the plugin, with nothing telling the user
why.

## What should happen
A link with a `plugin` the core can carry is built with it; one it cannot carry is refused with its reason, the
way the core refuses other links it cannot carry. Which plugins to carry (xray has none built in; mihomo carries
obfs, v2ray-plugin, shadow-tls and others) is a decision for the card.

## How to see it
Parse `ss://<base64 of method:password>@example.com:8388?plugin=obfs-local%3Bobfs%3Dhttp#test` with the core's
xray and mihomo parsers and read the outbound: no plugin, no error.

## Evidence
Grok's review, `review-grok-4.md` in the session scratchpad's `b0460-core-b/`: "Shadowsocks still cuts the query off
before any parser (`xrayconfig.go:542`, `mihomoconfig.go:1785`); that was already true."

## Notes
Older than Core B; Core B's shared query reader does not reach it because the query is cut before any reader.
