# B-0381: A download through «my proxy» is judged as if it came from the user's own network

Domain: data
Kind: defect
Weight: gets in the way
Found: 2026-11-09, the security review of B-0359's data branch
Related: B-0315, B-0359

## What happens

A subscription or geo download that goes through «Through my proxy» has remote hops: the user's proxy can
be anywhere, and it connects from its own network. The transport still records `everyHopOnUsersNetwork`
from the URL's host alone, so a URL at a local address (`http://192.168.1.5/sub/TOKEN`) fetched through such
a proxy is answered by whatever has that address on the proxy's network, and the response is trusted as
coming from the user's own network: it may replace the server list and name addresses on the user's network
and plain-text resolvers. B-0359 closed this for a relay (`RelayedUpdates` never counts as the user's
network, and a local address is never sent through one); `ProxiedUpdates` was left as B-0315 built it.

## What should happen

A response that arrived through a user's proxy is never judged as coming from the user's own network, and a
local address is either refused through a proxy or held to the strictest origin rules, as for a relay. The
person decides which: the proxy may be a LAN one on purpose (a gateway at home).

## How to see it

A transport test with a `ProxiedUpdates` route and a local URL: the answer comes back with
`everyHopOnUsersNetwork == true`.

## Notes

`lib/data/net/download_routes.dart` and `subscription_client.dart` (`HopTrail`), `geo_transport.dart`.
## Done, 2026-11-10

The person chose to hold the answer to the strictest rules while still carrying the address: a proxy at
home may fetch a subscription on the user's network, and what it brings back is never judged as coming
from there. outeAnswersFromUsersNetwork (lib/data/net/update_routes.dart) is true only for a direct
download, and subscription_client.dart reports everyHopOnUsersNetwork from it. A transport test with
a SOCKS5 proxy and a local address shows the address carried and the answer refused the user's network;
docs/map/data.md says so. The whole of the touched areas' tests and lutter analyze pass.

## Cost

Done by the coordinating session itself, no agents beyond the style review: one predicate and its test.
