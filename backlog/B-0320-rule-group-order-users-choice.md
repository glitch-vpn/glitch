# B-0320: The order of rule groups is a two-way switch, and a new provider's group is read first

Domain: data, app-ui, copy, design
Kind: decision
Weight: gets in the way
Found: 2026-10-28, the person's review of how strict the rules are against other clients
Related: B-0216, B-0341
Milestone: B-0072 (M6)

## What happens

«When rules disagree: Mine / Provider's» (`overrideProviderRules`, default Provider's) only puts all of the user's groups before or after the provider's, and the first group that matches wins. So by default a provider's `direct` beats the user's `block`, while `docs/map/vpn.md` claims a user's reject holds under any subscription.

## What should happen

The person, 2026-10-28: the user orders the rule groups, theirs and providers', in one list, with a line explaining that the first group that matches decides. A new provider's group joins at the end, so by default it loses to the user's groups; if the user drags it up, that is their choice. Android's split-tunnel app lists follow the same order. Blocks are not lifted above the order. The claim in `docs/map/vpn.md` goes. Design and copy first.
