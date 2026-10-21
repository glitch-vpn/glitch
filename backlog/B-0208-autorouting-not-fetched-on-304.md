# B-0208: A subscription that answers 304 leaves its autorouting address unread

Domain: data
Kind: defect
Weight: gets in the way
Found: 2026-10-21, the coordinator reading B-0044's branch, `lib/data/net/subscription_refresher.dart` (the 304 path never reaches `_applyRoutingCarrier`)
Related: B-0044, B-0202
Milestone: B-0067 (M1)
Size: S

## What happens

`routing.md` says the client fetches an `autorouting` address once per refresh. A refresh whose
subscription answers `304 Not Modified` reads no headers, so it never reaches the address: a provider
that serves rules from their own address and caches the subscription has its rules updated only when
the subscription itself changes. A failed fetch of the address likewise waits for the next change,
since the response's validators are stored.

## What should happen

A refresh reaches the subscription's last `autorouting` address whether the subscription answered 200
or 304, so the rules follow the address as the page says. B-0202 keeps that address on the provider's
row, which is what a 304 refresh would read it from; the page's «Nothing stored» is reworded there.

## How to see it

A subscription with `ETag` and a `routing: glitchvpn://autorouting/add/<url>` header; change the JSON at
`<url>` only; refresh: the subscription answers 304 and the address is not requested.

## Done

ca2f92d: a 304 refresh reads the kept autorouting address, within the switched-off and validator rules. Two reviews (domain, security) found the stale record; fixed before the merge. Not yet walked live on the phone.
