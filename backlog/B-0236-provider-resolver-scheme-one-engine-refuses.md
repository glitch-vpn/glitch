# B-0236: A provider's resolver that one engine cannot read fails the whole connect

Domain: data, vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the security review of the refusal-reasons fixes; mihomo v1.19.32 `parseNameServer`
Related: B-0220, B-0025
Milestone: B-0068 (M2)

## What happens

A provider's routing profile can name resolvers the app keeps but one engine rejects. mihomo's
`parseNameServer` reads udp, tcp, tls, http, https, quic, system, ts, et, dhcp and rcode; `h3://`,
`https+local://`, `tcp+local://` and `quic+local://` make it refuse the whole config ("unsupport
scheme"), so every mihomo server of that subscription fails to connect while the toggle for the
provider's own settings is on. `h3://` is read by neither engine: xray takes it for a UDP host name that
never resolves.

## What should happen

A resolver the session's engine cannot read is left out of that session's DNS (and named once among
the refused entries), the way an engine-specific rule is; the connect goes on with the rest. Nothing
leaks either way — this is a provider breaking its own users' connects.

## How to see it

A provider profile with `"dns":{"servers":["https+local://1.1.1.1/dns-query"]}`, the provider-settings
toggle on, a mihomo server: connect fails with the config refused.
