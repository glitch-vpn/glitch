# B-0043: A provider can name an address that ties the tunnel to the user's real IP

Domain: data, vpn
Kind: decision
Weight: gets in the way
Found: 2026-08-17, backlog "Open, needs Max"
Related: B-0001, B-0044

## What happens

One routing profile can ship `direct` for the provider's own beacon host and then name that host as
its `autorouting` address, so the app dials it outside the tunnel, with the user's real address, on
every resume while connected. The subscription fetch already has this property, and the provider picks
that host too, so the capability is not new in kind — but this address is chosen per response, never
stored and never shown, so nobody can audit it.

## What should happen

The person decides whether an address a response names is shown somewhere — on the provider's card,
in connection info — so the user can see where the app connects on a provider's word.

## Answer

Decided by the person on 2026-10-21: a provider's `autorouting` address carries the provider's rules
and is taken as it is, with no special handling. What is answered is the audit: the address the last
response named is shown in the subscription's details (B-0201, B-0202). This card closes, and moves
out of `private/`, when B-0201 merges.

## Done

5ad66694 (B-0201): a subscription's details show the `autorouting` address the provider's last response
named, beside the subscription's own address, so the user can see where the app connects on the
provider's word.
