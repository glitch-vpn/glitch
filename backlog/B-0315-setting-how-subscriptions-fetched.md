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

