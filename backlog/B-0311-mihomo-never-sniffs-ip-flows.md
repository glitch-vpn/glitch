# B-0311: mihomo never sniffs a flow addressed by IP, so domain rules miss it

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-28, the independent review of core `fix/m2-routing-edges`, run through mihomo's bridge
Related: B-0216, B-0308
Milestone: B-0068 (M2)
Lands in: libglitchcore, then the plugin, then this app

## What happens

`BuildConfig` (`internal/mihomoconfig/mihomoconfig.go:135`) replaces `raw.Sniffer` with a bare struct, so
`parse-pure-ip`, `force-dns-mapping` and `override-destination` are all false, and mihomo's sniffer acts
on no flow addressed by IP. A TLS SNI `blocked.test` to a public address went to the proxy, not blocked,
with sniffing on. Only names that came through fake-ip meet domain rules: an app with its own resolver, a
DoH bootstrap address or a hard-coded address escapes the user's and the provider's domain rules,
`block` and `direct` alike. The «sniffing» option does nothing on mihomo; xray sniffs such flows.

## What should happen

mihomo sniffs IP flows when sniffing is on (`parse-pure-ip: true`, `override-destination` stated false),
local networks stay skipped (`skip-dst-address`, already set), and an end-to-end test through the bridge
shows a sniffed blocked name to a public address blocked and `nas.local` to a local address direct.

## Decided, 2026-10-28

The person: ship it (core branch `fix/mihomo-sniff-ip-flows`, 819934f and 8591294, reviewed), with the
known limit written down: a sniffed name decides the route while the dial keeps the address, so a client
whose SNI or Host does not match its address meets the rules of the name.

## Done

Released in core v0.2.8, plugin v0.2.8; the app pins it.
