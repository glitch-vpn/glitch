# B-0315: Subscriptions and geo files on Android always download outside the tunnel

Domain: data, platform, app-ui, copy, design
Kind: feature
Weight: gets in the way
Found: 2026-10-28, the person's review of how strict the rules are against other clients
Related: B-0232
Milestone: B-0072 (M6)

## What happens

The app's package is excluded from the tunnel, so subscriptions, routing profiles and geo files always download directly; a provider's domain blocked in the country stays unreachable with the VPN on.

## What should happen

The person, 2026-10-28. Advanced settings gain «Use a proxy for updating subscriptions and geo files», a dropdown:

- **Directly.**
- **Through my proxy:** fields for an HTTP(S) or SOCKS proxy.
- **Through a chosen server:** a sheet picks a server, kept until changed. A provider's server that disappears on a refresh resets the choice to that provider's Auto with a notification; a user's own server the user deletes resets it to Directly with a notification.

Simple mode always tries through Auto across all of the user's servers. Design frames and copy first.

## Decisions, 2026-11-05

The person: «Download updates» (Directly / Through my proxy / Through a server) is on Windows as well
as Android, in Advanced › Connection; tapping the row opens the choices in a sheet on the phone and a
drawer on the desktop, the chosen server being part of «Through a server». The proxy is one field holding
the whole address (`socks5://user:pass@host:port`).


## Card
Goal: Subscriptions and geo files download the way the user chooses in «Download updates» (Directly / Through my proxy / Through a server, K15, NP15–NP17, NM17–NM22), opened in a sheet on the phone and a drawer on the desktop, the chosen server part of «Through a server»; and the phone's CONNECTION block has «Background downloads on Wi-Fi only», off by default (B-0324's decisions of 2026-11-05).
Out of scope: the desktop's Wi-Fi toggle (the desktop has none and always counts as unmetered).
Domains: data (the transport the refresher and the geo fetcher use, the stored choice — a schema step v27), platform (the phone's metered-network check, Android's per-app network routing for «Directly» while a tunnel is up), app-ui (the Connection rows and their panels).
Contract: the stored choice and the transport API the refresher and geo fetcher take.
Design: K15, NP15–NP17, NM17–NM22; the pages win. Read B-0315's and B-0324's *Decisions, 2026-11-05*.
Copy: merged (`settings.updates.*`, `settings.backgroundWifiOnly`).
Flows: from `dart run tool/areas.dart --files <changed>`.
Done when: each choice routes a refresh and a geo download as named (tests with a fake transport); a background download waits for Wi-Fi only when the toggle is on, a user-started one never waits; migration validated to 27; drawn on each shell and the phone, goldens looked at; analyze clean; areas' tests green; a walk on d3c7fce1 with the tunnel up for «Directly» and «Through a server».
Base: oss at c30cdc7c
