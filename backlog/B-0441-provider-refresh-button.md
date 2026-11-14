# B-0441: A provider has a Refresh button, and every server can be pinged and every subscription refreshed at once

Domain: app-ui, design, copy
Kind: idea
Weight: gets in the way
Found: 2026-11-14, the person's walk of the desktop app (M9, B-0401)
Related: B-0401

## What happens

Fetching a subscription's servers again is reachable only from the subscription's details; no refresh icon button stands beside a provider in the advanced or the simple shell, or on the phone.

## What should happen

A provider shows a refresh icon button where its servers are listed, which fetches the subscription now, with the same result toasts the details' refresh gives.

## How to see it

Windows, both shells, and the phone: look for a refresh beside a provider.

## Evidence

The person's report, 2026-11-14.

## Notes
The person, 2026-11-14: a refresh icon button in each provider's group header — the advanced servers table beside the ping and the menu, the simple shell's and the phone's provider header in the server list — turning while the request runs; on the phone the list also refreshes when pulled down. Beside them, one control pings every server, and one refreshes every subscription.

## Done

86610c1f..229a5531: a refresh button in each provider's group header (turning while it runs), «Update all» and «Ping all» at the head of the server list (the desktop toolbar beside the search; the phone's and the simple shell's panel header), pull-to-refresh on the phone, a toast when a single refresh cannot fetch; every label-less icon button carries its label as tooltip. Walked at 63e117b8 on the phone and Windows, the failed fetch made by turning the phone's network off.
