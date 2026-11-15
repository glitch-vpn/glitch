# B-0464: The DNS screen does not say when xray leaves the direct resolvers unused

Domain: vpn, app-ui, copy
Kind: defect
Weight: cosmetic
Found: 2026-11-15, core v0.2.19 (B-0459's fix), `internal/xrayconfig/dns.go`
Related: B-0310, B-0314, B-0330, B-0465

## What happens

On xray, with fake-ip on, in proxy-all, with `domainStrategy` set to IPIfNonMatch or IPOnDemand, the core
leaves the direct resolvers out of the session. The general resolvers answer every name through the proxy,
and the core logs that the direct ones were left out. The DNS screen still offers the direct resolvers as
if they applied.

## What should happen

Where the session's engine, mode and domain strategy leave the direct resolvers unused, the DNS screen
says so in a few words beside them, or the control reads as not applying. The copy follows the copy rules,
and the frame is checked on the pages first.

## How to see it

Set the engine to xray, fake-ip on, the catch-all through the proxy, a provider's or the user's
`domainStrategy` IPIfNonMatch, and a direct resolver. Connect at Logs: Debug: the core's line names the
direct resolvers as left out.
