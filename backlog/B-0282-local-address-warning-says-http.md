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
