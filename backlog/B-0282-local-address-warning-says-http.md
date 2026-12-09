# B-0282: A subscription at a local https address is warned about as an «insecure http link»

Domain: app-ui, copy
Kind: defect
Weight: cosmetic
Found: 2026-10-27, the docs work for B-0114
Related: B-0114
Milestone: B-0070 (M4)

## What happens

The confirmation of a subscription from outside shows step 2.3's warning (`addConfig.insecureLink`,
«insecure http link») for an http address and for one on the user's network (q51). For
`https://192.168.1.1/…` the line is untrue: the connection is https, the address is local.

## What should happen

A local address over https gets its own line (the copywriter proposes it, the person approves), an http
address keeps «insecure http link»; an http address on the user's network gets the http one.

## Copy, approved 2026-10-27 (т49)

`addConfig.localLink` «link to a local address» / «ссылка на локальный адрес» for a local address over
https; any http address, local or not, keeps `addConfig.insecureLink`.

## Done

fd6c90c8, 68d9c786: `SubscriptionAddressWarning` (`untrusted_input.dart`) decides the line for a link from
outside and a pasted address alike: any http address «insecure http link», a local address over https
«link to a local address», the yellow ring with either and Add still available. Goldens AS17/AM20 and
AS4/AM4 in the local case. A stored subscription's summary badge stays http-only: it says insecure, and a
local https address is not.
