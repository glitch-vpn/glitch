# B-0606: The tablet's Home has no server search

Domain: design, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-01, the coordinator, while the person asked for search on Home with Play
Related: B-0478, B-0605

## What happens

The tablet's landscape Home is the TV's page at touch density (B-0478), and the TV's page has no search,
since typing with a remote is a chore. A tablet has a keyboard, and a provider that gives hundreds of
servers leaves its servers to be scrolled for. The phone finds a server through K10's search across every
server and K11's search inside a provider.

## What should happen

The tablet's Home searches as the phone's sheets do: inside the open provider, and across every server
where the providers are chosen.

## How to see it

A tablet, or the `Medium_Tablet_API_34` emulator in landscape, with a provider of many servers.

## Notes

Home with Play draws its search first (B-0605, the person 2026-12-01: on the phone inside the chosen
provider; on the desktop at the top of the providers' column, across every server). The tablet's pages
(K36) take the same parts.
