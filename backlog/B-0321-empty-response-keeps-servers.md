# B-0321: An empty 200 response clears the server list

Domain: data
Kind: decision
Weight: gets in the way
Found: 2026-10-28, the person's review of how strict the rules are against other clients
Related: B-0316
Milestone: B-0067 (M1)

## What happens

An empty `200` clears the subscription's servers (`responses.md`), so a broken deploy at a provider wipes them. Providers also send an empty list on purpose when a subscription ends, and Happ clears the servers then.

## What should happen

The person, 2026-10-28: keep the old list. Proposed, waiting on the person: an empty body with no subscription headers is an error and keeps the list; a response with `subscription-userinfo` or other provider headers and no servers is the provider's own empty list and applies.
