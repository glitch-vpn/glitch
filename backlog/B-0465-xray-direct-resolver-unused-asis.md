# B-0465: On xray with fake-ip, a direct-tier name is not asked of the user's direct resolver

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-16, the phone walk of core v0.2.19 (qa), d3c7fce1, oss 4d865584
Related: B-0464, B-0460

## What happens

Engine xray, fake-ip on, the catch-all through the proxy, domain strategy AsIs, «DNS в обход VPN» set to a
resolver on the LAN (`192.168.1.9:5533`, plain). A direct-tier name (lenta.ru) goes out as a direct flow,
but xray resolves it through the general resolvers, by way of the proxy. The direct resolver receives
nothing. On mihomo, with the same setting, direct-tier names reach the direct resolver.

## What should happen

A direct-tier name is asked of the direct resolvers the user set, on both engines, unless the session's
strategy leaves them out (B-0464). Otherwise, the DNS screen says they do not apply.

## How to see it

Set the setting above, connect to a server at Logs: Debug, and send a query for a direct-tier name to
1.1.1.1:53 from the phone's shell. The probe script is in the walk's scratchpad `B-0459-qa/probe.py`.
Chrome uses its own DoH and Private DNS, so it does not reach the core's DNS.

## Evidence

The core logs `domain lenta.ru will use DNS in order: [FakeDNS DOH//cloudflare-dns.com UDP:1.1.1.1:53]`,
and the flow goes out with detour [direct]. The logging resolver got no query from the xray runs. In the
mihomo run it got lenta.ru, ria.ru and gazeta.ru, A and AAAA.

## Notes

Not a leak: the lookups go through the proxy. Not yet told apart:
- the app dropping a plain `ip:port` entry for xray (`supportsResolver`, `engine_support.dart`);
- the core leaving out a direct resolver on the local networks;
- the direct resolver getting no `domains` for the direct tier in proxy-all.

Start from the session's xray DNS block, which `GLITCH_DUMP_CONFIG` or a unit test of
`internal/xrayconfig/dns.go` shows.
