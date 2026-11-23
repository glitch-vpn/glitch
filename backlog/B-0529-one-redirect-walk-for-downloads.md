# B-0529: Subscription and geo downloads walk redirects with two copies of one policy

Domain: data, vpn
Kind: debt
Weight: gets in the way
Found: 2026-11-23, a review of duplicated mechanisms, weighed against the next changes on the board
Related: B-0527

## What happens

`lib/data/net/subscription_client.dart:98-103, 130-231, 234-264, 284-290` and `lib/data/geo/geo_transport.dart:103-108, 204-325, 333-370, 414-419` each carry the redirect loop (`routeMayCarry` per hop, `redirectTarget` against the origin, five hops, draining under the stall timeout), a capped body read with stall and total deadlines, the error-to-`TransportFailure` switch and the User-Agent. Six commits changed both the same way (a9b09648, d9c390eb, e7b6bf3e, 18fe0dad, 33259cdb, c44593ac); one reached geo only: d055d5bb sends the stored ETag and Last-Modified to every hop, while the subscription still sends them on the first hop only, its comment arguing the opposite.

## What should happen

One hop walker in `lib/data/net/` handing the final response back, with one capped body reader and one error mapping; each transport keeps its own (the HWID header and hop facts for subscriptions; 304/200, the size check and streaming to a file for geo). The card settles one rule for the ETag across hops.

## Notes

The next changes that hit both copies: B-0460 sends subscriptions and geo along one chosen path. 3 files, about −80 lines; security-sensitive (a security review), though the policy itself is in `address_policy.dart`.
