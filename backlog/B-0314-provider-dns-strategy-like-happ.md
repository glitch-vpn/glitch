# B-0314: A provider's DNS and domain strategy apply only behind a global consent switch

Domain: data, vpn
Kind: decision
Weight: gets in the way
Found: 2026-10-28, the person's review of how strict the rules are against other clients
Related: B-0310, B-0309, B-0320, B-0341
Milestone: B-0067 (M1)

## What happens

A provider profile's DNS and `domainStrategy` apply only with «Allow providers use their own settings», off by default, so a profile written for Happ silently routes worse here.

## What should happen

The person, 2026-10-28: do as Happ does. A provider's profile applies its DNS and domain strategy; which subscriptions to add, and which group wins, is the user's choice (B-0320). The consent switch goes. Lands after B-0310 and B-0309, so a provider's IPIfNonMatch or IPOnDemand works and leaks nothing.
