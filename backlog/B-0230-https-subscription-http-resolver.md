# B-0230: An https subscription can name an http resolver

Domain: data
Kind: defect
Weight: gets in the way
Found: 2026-10-21, the conformance suites of routing.md and geo.md
Related: B-0081, B-0082
Milestone: B-0067 (M1)
Size: S

## What happens

`_allowedResolvers` drops only local resolvers; routing.md's rule that an https subscription may not
name an http address is not applied to `dns.servers` or `dns.directServers`.

## What should happen

A provider's resolver is held to the subscription's transport as its other addresses are.

## Done

9046ba9: `resolverTransportAllowed` refuses an `http://` resolver named by an `https` subscription, and `_allowedResolvers` drops it from `dns.servers` and `dns.directServers`.
