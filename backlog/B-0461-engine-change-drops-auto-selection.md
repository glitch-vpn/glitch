# B-0461: Changing the engine back to Auto connects to a single server, not Auto

Domain: vpn, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-15, the DNS walk at 3d479944 on the phone (d3c7fce1), seen once
Related: B-0413, B-0411

## What happens

On the phone, with «Авто» selected as the server, changing Engine from Xray-Core back to Auto and
connecting went to one server (the person's awg server) instead of Auto; selecting «Авто» again fixed it.

## What should happen

An engine change keeps the server selection as it was; if the selection cannot be carried by the new
engine, the app says so instead of quietly picking another.

## How to see it

Phone, Advanced: select «Авто», set Engine to Xray-Core, connect, disconnect, set Engine back to Auto,
connect — note which server the session uses.

## Evidence

The walk's report.

2026-11-20: A fake-service test passes on both the walk's app commit (`3d479944`) and the
`oss` base (`db0e2b63`). It selects Auto across providers with a VLESS and an AmneziaWG
server, starts a fake Xray session with only the VLESS link, disconnects, and returns Engine to
Auto. Home and the stored selection still hold Auto, and the next request contains both links.
The engine setting writes only the engine mode, and Home narrows the pool for each session.
The same sequence passes for a provider's Auto and for Favourites' Auto
(`SelectedBalancer`): the selection and the next request's pool survive the round trip, and a
provider's own pool is not narrowed to the pinned engine at all.
The original phone observation remains unverified.

## Notes

Perhaps the engine change narrows the stored choice to what the pinned engine can carry (Xray cannot
carry awg, so Auto under Xray excludes it) and does not widen it back.
