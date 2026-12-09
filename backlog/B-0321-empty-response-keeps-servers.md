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

The person, 2026-10-28: told apart by the headers, since the body is empty either way. A `200` with an empty body and none of the subscription headers (`subscription-userinfo`, `profile-title` and the rest) is a broken deploy, a stranger's server or a network's stub, and keeps the old list; the same with the provider's headers is the provider's own empty list, as when a subscription ends, and applies, as in Happ. The published pages say so.

## Done

40df8e8d..7c465897 on oss; the provider page says so (docs repo).
