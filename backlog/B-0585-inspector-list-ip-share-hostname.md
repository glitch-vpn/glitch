# B-0585: The phone's Inspector listed bare IP addresses where its Share text named hosts

Domain: app-ui, vpn
Kind: defect
Weight: cosmetic
Found: 2026-11-26, B-0577's QA walk on the phone (xray, vless grpc)
Related: B-0311, B-0577

## What happens

During a recording the first rows the phone's Routing Inspector showed were addresses such as
`140.82.113.22:443`, while the Share preview of the same buffer began with `example.com:443` and
`safebrowsing.googleapis.com:443`. Host names appeared in the list later.

## What should happen

The list and what Share writes show the same host for the same route.

## How to see it

Phone, xray server, start a recording, browse a few sites, open the Inspector and then Share; compare
the first rows.

## Notes

Not confirmed as one route drawn two ways: the preview's first rows may be older routes than the
list's top rows in view. Suspected: the sniffed host against the destination address, or the
redactor writing a host the row does not draw. B-0311 is mihomo's unsniffed IP flows.
